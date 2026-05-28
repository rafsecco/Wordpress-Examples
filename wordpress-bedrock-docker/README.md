# WordPress Bedrock Docker

Ambiente de desenvolvimento e homologação para WordPress usando [Bedrock](https://roots.io/bedrock/), Docker Compose, PHP 8.3, Nginx, MySQL 8 e Redis.

## Stack

| Serviço  | Imagem / Versão        | Função                        |
|----------|------------------------|-------------------------------|
| Nginx    | nginx:1.25-alpine      | Proxy reverso + FastCGI cache |
| PHP      | php:8.3-fpm            | Aplicação + Xdebug (dev)      |
| MySQL    | mysql:8.0              | Banco de dados                |
| Redis    | redis:7-alpine         | Cache de objetos              |

## Pré-requisitos

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (com Docker Compose v2)
- VS Code com as extensões recomendadas (`.vscode/extensions.json`)

## Início rápido

```bash
# 1. Copie o arquivo de variáveis de ambiente
cp .env.example .env

# 2. Ajuste as variáveis no .env (banco, salts, URL)

# 3. Suba o ambiente de desenvolvimento
docker compose up -d

# 4. Acesse o WordPress
# http://localhost:8080
```

Na primeira inicialização o container PHP clona o Bedrock, gera o `.env` do WordPress e configura as permissões automaticamente.

## Estrutura do repositório

```
.
├── docker/
│   ├── nginx/
│   │   ├── dev.conf          # Nginx — desenvolvimento
│   │   └── hml.conf          # Nginx — homologação
│   └── php/
│       ├── Dockerfile         # Imagem de produção / HML
│       ├── Dockerfile.dev     # Imagem de desenvolvimento (+ Xdebug)
│       ├── entrypoint.sh      # Inicialização do Bedrock e geração do .env
│       ├── php.ini            # PHP — produção
│       ├── php-dev.ini        # PHP — desenvolvimento (erros visíveis, OPcache off)
│       ├── xdebug.ini         # Configuração do Xdebug
│       └── zzz-custom.conf    # PHP-FPM: preserva variáveis de ambiente Docker
├── docs/
│   ├── INFRASTRUCTURE.md      # Referência de infraestrutura e Nginx
│   └── SECURITY.md            # Políticas de segurança
├── src/
│   ├── themes/                # Temas customizados
│   ├── plugins/
│   │   └── custom/            # Plugins customizados (rastreados no git)
│   ├── mu-plugins/            # Must-use plugins
│   ├── uploads/               # Uploads (ignorado no git)
│   └── robots.txt
├── .env.example
├── docker-compose.yml         # Ambiente de desenvolvimento
└── docker-compose.hml.yml     # Ambiente de homologação
```

> O Bedrock **não existe no host**. Ele é instalado dentro do volume do container PHP pelo `entrypoint.sh`.

## Variáveis de ambiente

Copie `.env.example` para `.env` e preencha os valores:

```dotenv
# Banco de dados
DB_NAME=wordpress
DB_USER=wordpress
DB_PASSWORD=secret
DB_ROOT_PASSWORD=secret
DB_HOST=mysql
DB_PREFIX=wp_

# WordPress
WP_ENV=development
WP_HOME=http://localhost:8080

# Portas expostas no host
NGINX_PORT=8080
MYSQL_PORT=3306

# Salts — gere em https://roots.io/salts/
AUTH_KEY=...
SECURE_AUTH_KEY=...
# ... (demais salts)
```

## Ambientes

### Desenvolvimento (`docker-compose.yml`)

- PHP com Xdebug habilitado na porta **9003**
- OPcache desabilitado para recarregamento imediato de código
- Erros PHP visíveis no browser
- Nginx expõe a porta `${NGINX_PORT}` (padrão `8080`)

```bash
docker compose up -d
docker compose logs -f php
```

### Homologação (`docker-compose.hml.yml`)

- PHP sem Xdebug, OPcache habilitado
- Headers de segurança completos no Nginx
- Cache de assets com `immutable` (1 ano)
- Porta padrão `80`; MySQL não exposto externamente

```bash
docker compose -f docker-compose.hml.yml up -d
```

## Xdebug (VS Code)

O arquivo `.vscode/launch.json` já está configurado. Basta:

1. Abrir a aba **Run and Debug** no VS Code (`Ctrl+Shift+D`)
2. Selecionar **Listen for Xdebug** e pressionar `F5`
3. Adicionar um breakpoint e recarregar a página

| Parâmetro    | Valor                  |
|--------------|------------------------|
| Porta        | 9003                   |
| IDE Key      | VSCODE                 |
| Path mapping | `/var/www/html/web/app` → `${workspaceFolder}/src` |

## Desenvolvimento de temas e plugins

O código customizado fica em `src/` e é montado como volume dentro do container:

| Host                  | Container                              |
|-----------------------|----------------------------------------|
| `src/themes/`         | `/var/www/html/web/app/themes/`        |
| `src/plugins/custom/` | `/var/www/html/web/app/plugins/custom/`|
| `src/mu-plugins/`     | `/var/www/html/web/app/mu-plugins/`    |
| `src/uploads/`        | `/var/www/html/web/app/uploads/`       |

Edições nos arquivos em `src/` são refletidas imediatamente no container.

## WP-CLI

O WP-CLI está instalado na imagem PHP:

```bash
docker compose exec php wp --info
docker compose exec php wp plugin list
docker compose exec php wp cache flush
```

## Comandos úteis

```bash
# Subir containers
docker compose up -d

# Parar containers
docker compose down

# Ver logs em tempo real
docker compose logs -f

# Acessar o shell do PHP
docker compose exec php bash

# Executar WP-CLI
docker compose exec php wp <comando>

# Rebuild da imagem PHP (após alterar Dockerfile)
docker compose build php
docker compose up -d php
```

## Convenções de código

- **PHP**: `strict_types=1`, classes/services para lógica, evitar lógica pesada em templates
- **CSS**: metodologia BEM, evitar CSS global excessivo
- **JavaScript**: ES modules, evitar jQuery quando possível
- **WordPress**: sempre usar hooks/filters, escaping obrigatório (`esc_html`, `esc_attr`, `wp_kses_post`), seguir o [WordPress Coding Standard](https://developer.wordpress.org/coding-standards/wordpress-coding-standards/)
- **Nunca** editar o core WordPress (`/var/www/html/web/wp`)

## Performance

| Recurso      | Config                        | Ambiente |
|--------------|-------------------------------|----------|
| OPcache      | 256 MB, 20000 arquivos        | Produção |
| Redis        | Cache de objetos              | Todos    |
| FastCGI Cache| Obrigatório via Nginx         | Todos    |
| Gzip         | Habilitado no Nginx           | Todos    |
| Brotli       | Habilitado quando disponível  | Todos    |

## Segurança

- XML-RPC desabilitado
- Execução de PHP bloqueada em `/uploads`
- Arquivos ocultos (`.*`) bloqueados pelo Nginx
- Headers de segurança aplicados em HML/produção

Consulte [docs/SECURITY.md](docs/SECURITY.md) e [docs/INFRASTRUCTURE.md](docs/INFRASTRUCTURE.md) para detalhes completos.

## Próximas implementações

- **Uploads de documentos restritos (PDF, DOC, XLS, PPT):** documentos enviados via painel WordPress são públicos por URL direta. A ser implementado controle de acesso via plugin de download com autenticação (ex: Download Monitor) ou armazenamento externo com URLs assinadas (ex: AWS S3, Cloudflare R2).

## Extensões VS Code recomendadas

Definidas em `.vscode/extensions.json`:

- **PHP Intelephense** — autocomplete e análise estática
- **PHP Debug** — integração com Xdebug
- **php cs fixer** — formatação PSR-12
- **Docker** — gerenciamento de containers
- **WordPress Toolbox** — snippets WordPress
- **GitLens** — histórico git inline
- **SonarLint** — análise de qualidade de código
