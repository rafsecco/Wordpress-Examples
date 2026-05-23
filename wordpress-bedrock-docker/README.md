# WordPress Bedrock — Ambiente Docker (DEV + HML)

Ambiente de desenvolvimento e homologação para WordPress usando [Roots Bedrock](https://roots.io/bedrock/), Docker e Docker Compose.

> **Stack:** PHP 8.3-FPM · Nginx 1.27 · MySQL 8.0 · Redis 7.2 · Mailhog · WP-CLI · Composer
> **Build:** Multi-stage Docker — WordPress core e Bedrock ficam **dentro da imagem**, não no repositório

---

## Índice

- [Visão Geral](#visão-geral)
- [Pré-requisitos](#pré-requisitos)
- [Estrutura do Projeto](#estrutura-do-projeto)
- [Ambientes](#ambientes)
- [Setup DEV (local)](#setup-dev-local)
- [Setup HML (on-premise)](#setup-hml-on-premise)
- [Referência de Comandos](#referência-de-comandos)
- [Serviços e Portas](#serviços-e-portas)
- [Configuração do .env](#configuração-do-env)
- [WP-CLI](#wp-cli)
- [Banco de Dados](#banco-de-dados)
- [VS Code](#vs-code)
- [Troubleshooting](#troubleshooting)

---

## Visão Geral

```
┌─────────────────────────────────────────────────────────┐
│                    AMBIENTE DEV (local)                 │
│                                                         │
│  Browser → Nginx :8080 → PHP-FPM (socket) → MySQL       │
│                       └──────────────────→ Redis        │
│  Email →  Mailhog :8025                                 │
└─────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────┐
│                  AMBIENTE HML (on-premise)              │
│                                                         │
│  Internet → [Proxy Reverso/Firewall do Host]            │
│               └→ Nginx :80/:443 → PHP-FPM → MySQL       │
│                                          └→ Redis       │
│  Email →  Mailhog (acesso via SSH tunnel :8025)         │
│  Backup → mysql-backup (cron 02:00 diário)              │
└─────────────────────────────────────────────────────────┘
```

O projeto usa o padrão de **override** do Docker Compose: o `docker-compose.yml` define a base (válida para DEV), e o `docker-compose.hml.yml` sobrepõe apenas o que muda para HML — sem duplicação de configuração.

---

## Pré-requisitos

| Ferramenta                        | Versão mínima | Verificar                |
| --------------------------------- | ------------- | ------------------------ |
| Docker Desktop (ou Docker Engine) | 24+           | `docker --version`       |
| Docker Compose v2                 | 2.20+         | `docker compose version` |
| Git                               | qualquer      | `git --version`          |
| Make                              | qualquer      | `make --version`         |
| curl                              | qualquer      | `curl --version`         |

> **Composer e PHP locais não são necessários** — tudo roda dentro dos containers.

---

## Estrutura do Projeto

```
wordpress-bedrock-docker/
│
├── docker-compose.yml          # Base DEV: nginx, php, mysql, redis, mailhog
├── docker-compose.hml.yml      # Override HML: ajustes de produção
│
├── .env.example                # Template de variáveis (Docker + Bedrock)
├── .env.hml.example            # Template HML
├── .gitignore
├── Makefile                    # Atalhos para todos os comandos
│
├── docker/
│   ├── php/
│   │   ├── Dockerfile          # Multi-stage: builder (Composer) + runtime (PHP-FPM)
│   │   ├── composer.json       # ← Define WordPress + plugins (versionado)
│   │   ├── composer.lock       # ← Lock file (versionado)
│   │   ├── bedrock-config/     # ← Config do Bedrock (versionado)
│   │   │   ├── application.php
│   │   │   └── environments/
│   │   ├── php.ini
│   │   ├── php-fpm.conf
│   │   └── healthcheck.sh
│   │
│   ├── nginx/
│   │   ├── Dockerfile
│   │   ├── nginx.conf
│   │   └── wordpress.conf
│   │
│   └── mysql/
│       └── init/01-init.sql
│
├── site/
│   └── web/
│       └── app/                # ← SEU CÓDIGO (único conteúdo WP no repo)
│           ├── themes/         # ← Seu tema
│           ├── plugins/        # ← Seus plugins customizados
│           └── mu-plugins/     # ← Seus mu-plugins
│
└── scripts/
    ├── setup.sh                # Setup automatizado
    └── generate-salts.sh       # Gerador de salts (usa Python, sem bugs de escaping)
```

> **O que fica fora do repositório:** `vendor/`, `web/wp/` (WordPress core), `web/app/uploads/`
> — tudo isso fica **dentro da imagem Docker** gerada pelo `docker build`.

Após o `make build` (ou `make install`), o Bedrock é instalado **dentro da imagem Docker**.
O repositório contém apenas o seu código em `site/web/app/`:

```
wordpress-bedrock-docker/
└── site/
    └── web/
        └── app/                 # ← montado em /var/www/html/web/app no container
            ├── themes/          # ← seu tema customizado
            ├── plugins/         # ← seus plugins customizados
            └── mu-plugins/      # ← seus mu-plugins
```

Dentro do container, a estrutura completa é:
```
/var/www/html/                   # WordPress Bedrock (dentro da imagem)
├── vendor/                      # Dependências Composer (imagem)
├── config/                      # Configuração Bedrock (imagem)
├── web/
│   ├── wp/                      # WordPress core (imagem)
│   ├── wp-config.php            # Bootstrap Bedrock (imagem)
│   ├── index.php                # Entry point (imagem)
│   └── app/                     # ← volume montado do repositório
│       ├── themes/              # seu tema
│       ├── plugins/             # seus plugins
│       ├── mu-plugins/          # seus mu-plugins
│       └── uploads/             # volume Docker nomeado (persistente)
└── .env                         # ← .env da raiz montado via volume
```

---

## Ambientes

|                       | DEV                   | HML                                 |
| --------------------- | --------------------- | ----------------------------------- |
| **Objetivo**          | Desenvolvimento local | Validação / QA on-premise           |
| **Xdebug**            | ✅ Ativado             | ❌ Desativado                        |
| **OPcache**           | `revalidate_freq=2`   | `revalidate_freq=60`                |
| **Mailhog**           | Porta `8025` pública  | Porta `127.0.0.1:8025` (SSH tunnel) |
| **MySQL**             | Porta `3306` exposta  | Porta interna apenas                |
| **Redis**             | Sem senha             | Com senha (`REDIS_PASSWORD`)        |
| **Backup automático** | ❌                     | ✅ Diário às 02:00                   |
| **Arquivo .env**      | `.env`                | `.env.hml`                          |

---

## Setup DEV (local)

### Opção A — Setup automatizado (recomendado)

```bash
# Clone o repositório
git clone <seu-repositorio> meu-projeto
cd meu-projeto

# Execute o setup (faz tudo: .env, Bedrock, build, WP install)
chmod +x scripts/setup.sh
./scripts/setup.sh
```

O script irá:
1. Verificar dependências (Docker, Git, curl)
2. Criar o `.env` a partir do `.env.example`
3. Gerar WordPress salts automaticamente
4. Inicializar o Bedrock via Composer
5. Buildar as imagens Docker
6. Subir os containers
7. Instalar o WordPress (criar tabelas + admin)
8. Ajustar permissões

Ao final, as credenciais de acesso são exibidas no terminal.

---

### Opção B — Passo a passo manual

**1. Configurar variáveis de ambiente**

```bash
cp .env.example .env
# Edite o .env com suas preferências
```

**2. Gerar salts do WordPress**

```bash
./scripts/generate-salts.sh .env
```

**3. Inicializar o Bedrock**

```bash
# Com Composer local:
composer create-project roots/bedrock . --no-interaction

# Sem Composer (usa container):
docker run --rm -v "$(pwd):/app" -w /app composer:latest \
  create-project roots/bedrock . --no-interaction
```

**4. Subir os containers**

```bash
make up
# ou: docker compose --env-file .env up -d
```

**5. Instalar WordPress**

```bash
make wp-install
```

**6. Acessar o site**

| URL                                  | Serviço          |
| ------------------------------------ | ---------------- |
| `http://localhost:8080`              | Site WordPress   |
| `http://localhost:8080/wp/wp-admin/` | Painel admin     |
| `http://localhost:8025`              | Mailhog (emails) |

---

## Setup HML (on-premise)

### Pré-requisitos no servidor HML

- Docker Engine 24+ e Docker Compose v2
- Git
- Make
- `curl`
- Porta 80 e 443 abertas no firewall (se expor Nginx diretamente)

### Passo a passo

**1. Clonar o repositório no servidor**

```bash
git clone <seu-repositorio> /opt/wordpress
cd /opt/wordpress
```

**2. Configurar variáveis HML**

```bash
cp .env.hml.example .env.hml
nano .env.hml   # Ajuste URL, senhas, etc.
```

Variáveis essenciais para ajustar:

```env
APP_ENV=homologation
WP_HOME=https://hml.seusite.com.br
DB_PASSWORD=SENHA_FORTE_AQUI
MYSQL_ROOT_PASSWORD=OUTRA_SENHA_FORTE
REDIS_PASSWORD=SENHA_REDIS
MYSQL_BACKUP_PATH=/opt/backups/mysql
```

**3. Gerar salts**

```bash
./scripts/generate-salts.sh .env.hml
```

**4. Inicializar Bedrock**

```bash
docker run --rm -v "$(pwd):/app" -w /app composer:latest \
  create-project roots/bedrock . --no-interaction
```

**5. Subir o ambiente HML**

```bash
make hml-up
# ou: docker compose -f docker-compose.yml -f docker-compose.hml.yml --env-file .env.hml up -d
```

**6. Instalar WordPress**

```bash
make hml-shell
# Dentro do container:
wp core install \
  --url=https://hml.seusite.com.br \
  --title="Meu Site HML" \
  --admin_user=admin \
  --admin_password=SenhaSegura123! \
  --admin_email=admin@seusite.com.br \
  --allow-root
```

**7. Configurar proxy reverso (se necessário)**

Se houver um proxy reverso (Nginx, Apache, HAProxy) na frente do container, adicione ao `docker-compose.hml.yml` sob o serviço `nginx`:

```yaml
ports:
  - "80:80"
  - "443:443"
```

E coloque os certificados SSL em `docker/nginx/ssl/`:
- `docker/nginx/ssl/fullchain.pem`
- `docker/nginx/ssl/privkey.pem`

**8. Acessar email via SSH tunnel (Mailhog)**

No HML o Mailhog só escuta em `127.0.0.1`. Para acessar:

```bash
# Na sua máquina local:
ssh -L 8025:localhost:8025 user@hml-servidor
# Abra: http://localhost:8025
```

---

## Referência de Comandos

### DEV

```bash
make up              # Sobe todos os containers DEV
make down            # Para todos os containers DEV
make restart         # Reinicia containers DEV
make rebuild         # Rebuild das imagens sem cache + up
make logs            # Logs de todos os serviços (Ctrl+C para sair)
make logs-php        # Logs só do PHP-FPM
make logs-nginx      # Logs só do Nginx
make shell           # Shell bash no container PHP
make shell-nginx     # Shell no container Nginx
make shell-mysql     # Shell no container MySQL
make ps              # Lista containers em execução
make validate        # Valida sintaxe dos arquivos docker-compose
```

### HML

```bash
make hml-up          # Sobe ambiente HML
make hml-down        # Para ambiente HML
make hml-restart     # Reinicia containers HML
make hml-rebuild     # Rebuild sem cache + up HML
make hml-logs        # Logs HML
make hml-shell       # Shell PHP no HML
make hml-deploy      # Deploy completo: git pull + rebuild + up
```

### WP-CLI

```bash
make wp CMD="plugin list"              # Listar plugins
make wp CMD="plugin update --all"      # Atualizar todos os plugins
make wp CMD="theme list"               # Listar temas
make wp CMD="user list"                # Listar usuários
make wp CMD="cache flush"              # Limpar cache
make wp-install                        # Instalar WordPress (primeira vez)
make wp-core-update                    # Atualizar WP core (DEV)
make hml-wp-core-update                # Atualizar WP core (HML)
make wp-cache-flush                    # Limpar cache Redis/objeto
make wp-search-replace OLD=http://antigo.com NEW=https://novo.com
```

### Banco de Dados

```bash
make db-connect                        # Abre MySQL CLI (DEV)
make db-export                         # Exporta dump → backups/dump_YYYY-MM-DD.sql.gz
make db-import FILE=backups/dump.sql.gz # Importa dump
make db-reset                          # ⚠️  Apaga e recria o banco (DEV)
```

### Setup e Utilitários

```bash
make install         # Setup completo DEV (primeira vez)
make salts           # Gera novos WordPress salts
make composer        # Instala dependências Composer
make composer-update # Atualiza dependências Composer
make permissions     # Corrige permissões de arquivos
make prune           # Remove containers/volumes/imagens não usados
make help            # Exibe todos os comandos disponíveis
```

---

## Serviços e Portas

### DEV

| Serviço      | Porta          | URL                      |
| ------------ | -------------- | ------------------------ |
| Nginx        | `8080` (HTTP)  | `http://localhost:8080`  |
| Nginx        | `8443` (HTTPS) | `https://localhost:8443` |
| MySQL        | `3306`         | `localhost:3306`         |
| Redis        | `6379`         | `localhost:6379`         |
| Mailhog UI   | `8025`         | `http://localhost:8025`  |
| Mailhog SMTP | `1025`         | `localhost:1025`         |

> As portas podem ser alteradas no `.env` via `NGINX_HTTP_PORT`, `NGINX_HTTPS_PORT`, etc.

### HML

Nenhuma porta é exposta diretamente ao host por padrão (exceto Mailhog em `127.0.0.1`). O acesso externo é gerenciado pelo firewall/proxy reverso do servidor.

---

## Configuração do .env

### Variáveis principais

```env
# Ambiente
APP_ENV=development        # development | homologation | production
APP_DEBUG=true

# URLs (sem barra no final)
WP_HOME=http://localhost:8080
WP_SITEURL=${WP_HOME}/wp   # Bedrock: WP sempre em /wp

# Banco de dados
DB_NAME=wordpress
DB_USER=wordpress
DB_PASSWORD=wordpress_secret
DB_HOST=mysql              # Nome do serviço Docker

# Redis
REDIS_HOST=redis           # Nome do serviço Docker
REDIS_PORT=6379
WP_CACHE=true

# SMTP (aponta para Mailhog em DEV/HML)
SMTP_HOST=mailhog
SMTP_PORT=1025

# Portas expostas pelo Nginx
NGINX_HTTP_PORT=8080
NGINX_HTTPS_PORT=8443
```

### WordPress Salts

Gere as salts automaticamente:

```bash
./scripts/generate-salts.sh .env
```

Ou acesse [roots.io/salts](https://roots.io/salts.html) e copie para o `.env`.

---

## WP-CLI

O WP-CLI está disponível dentro do container PHP. Use via `make wp` ou diretamente:

```bash
# Via Makefile
make wp CMD="plugin list"

# Direto no container
docker compose exec php wp plugin list --allow-root

# Criar usuário
make wp CMD="user create joao joao@email.com --role=editor --user_pass=Senha123"

# Exportar/importar conteúdo
make wp CMD="export --dir=/var/www/html/backups"

# Ativar plugin
make wp CMD="plugin activate redis-cache"

# Flush de cache Redis
make wp CMD="redis enable"
make wp CMD="cache flush"
```

---

## Banco de Dados

### Exportar backup

```bash
make db-export
# Salva em: ./backups/dump_YYYY-MM-DD_HHMMSS.sql.gz
```

### Importar dump

```bash
make db-import FILE=backups/dump_2026-05-23_120000.sql.gz
```

### Migrar de DEV para HML

```bash
# 1. Exporte do DEV
make db-export

# 2. Copie para o servidor HML
scp backups/dump_*.sql.gz user@hml-servidor:/opt/wordpress/backups/

# 3. No servidor HML, importe e faça search-replace de URL
make db-import FILE=backups/dump_*.sql.gz
make wp CMD="search-replace 'http://localhost:8080' 'https://hml.seusite.com.br' --allow-root"
```

---

## VS Code

O projeto inclui configuração completa para VS Code com profile, extensões, settings e Xdebug já configurados.

### Setup rápido — importar o profile

1. `Ctrl+Shift+P` → `Profiles: Import Profile...`
2. Selecione o arquivo **`php-wordpress.code-profile`** na raiz do projeto
3. Clique em **Create Profile** — o VS Code instala as 15 extensões automaticamente
4. `Ctrl+Shift+P` → `Profiles: Switch Profile` → **PHP WordPress**

> Para o guia completo (Xdebug, Dev Containers, WordPress Stubs), veja [`.vscode/SETUP.md`](.vscode/SETUP.md).

### Arquivos incluídos

| Arquivo                      | Descrição                                                |
| ---------------------------- | -------------------------------------------------------- |
| `php-wordpress.code-profile` | Profile importável com extensões + settings              |
| `.vscode/extensions.json`    | Recomendações automáticas ao abrir o projeto             |
| `.vscode/settings.json`      | Settings do workspace (PHP CS Fixer, Intelephense, etc.) |
| `.vscode/launch.json`        | Configurações de debug (Xdebug na porta 9003)            |
| `.vscode/SETUP.md`           | Guia detalhado de configuração                           |

### Usar Xdebug

Com os containers rodando (`make up`) e `XDEBUG_MODE=debug` no `.env`:

1. Coloque um breakpoint no código
2. `Ctrl+Shift+D` → selecione **"PHP: Xdebug (Docker DEV)"** → `F5`
3. Acesse a página no browser — o VS Code para no breakpoint

---

## Troubleshooting

### Containers não sobem

```bash
# Ver logs detalhados
make logs

# Validar arquivos compose
make validate

# Verificar se as portas estão livres
lsof -i :8080 -i :3306 -i :6379
```

### Erro de permissão em uploads

```bash
make permissions
```

### WordPress não conecta ao banco

1. Verifique se o MySQL está saudável: `make ps`
2. Confira as variáveis no `.env`: `DB_HOST` deve ser `mysql` (nome do serviço)
3. Aguarde o MySQL terminar de inicializar (pode levar 30s na primeira vez)

```bash
# Testar conexão manualmente
make db-connect
```

### Composer falha no build

```bash
# Rebuild sem cache
make rebuild

# Ou instale dependências manualmente após subir
make composer
```

### Mailhog não recebe emails

Confirme que o WordPress está configurado para usar SMTP. Instale o plugin [WP Mail SMTP](https://wordpress.org/plugins/wp-mail-smtp/) e aponte para:
- **Host:** `mailhog`
- **Port:** `1025`
- **Encryption:** None / No SSL

Ou adicione ao `config/application.php` do Bedrock:

```php
Config::define('SMTP_HOST', env('SMTP_HOST') ?: 'mailhog');
Config::define('SMTP_PORT', env('SMTP_PORT') ?: 1025);
```

### Redis não funciona

```bash
# Verifique se o plugin Redis Object Cache está ativo
make wp CMD="plugin status redis-cache"

# Ative o cache
make wp CMD="redis enable"

# Teste conexão Redis
docker compose exec redis red