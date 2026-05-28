# Projeto WordPress Bedrock

## Stack

- WordPress Bedrock
- Docker Compose
- PHP 8.3
- redis
- Nginx
- MySQL 8
- Xdebug
- VS Code

## Estrutura

- O Bedrock NÃO existe no host. Ele é clonado dentro do container PHP.
- Temas ficam em `/src/themes`
- Plugins ficam em `/src/plugins`
- Plugins customizados ficam em `/src/plugins/custom`
- mu-Plugins ficam em `/src/mu-plugins`
- uploads ficam em `/src/uploads`

## Regras importantes

- Nunca editar arquivos do core WordPress
- Nunca editar `/var/www/html/web/wp` ou o wp-core
- Preferir hooks e filters WordPress
- Sempre usar escaping:
  - esc_html
  - esc_attr
  - wp_kses_post
- Seguir WordPress Coding Standards
- Priorizar funções nativas WP
- Evitar queries SQL diretas
- Nunca usar Apache
- Sempre usar FastCGI cache
- Plugins customizados ficam em wp-content/plugins/custom
- Configurações nginx ficam em /docker/nginx
- Todo deploy usa zero downtime


## Docker

- Containers:
  - nginx
  - php
  - mysql
  - redis

## Xdebug

- Porta 9003
- pathMappings:
  `/var/www/html/web/app -> ${workspaceFolder}/src`

## Front-end

- Os arquivos de origem permanecem em /src
- Os ativos de produção são gerados em /dist
- Nunca edite arquivos dentro de /dist manualmente
- O JS usa módulos ES
- Os ativos estáticos usam nomes de arquivo com hash

## Convenções

### PHP

- strict types quando possível
- evitar lógica pesada em templates
- usar classes/services quando fizer sentido

### CSS

- usar BEM
- evitar CSS global excessivo

### JavaScript

- módulos ES
- evitar jQuery quando possível

## Antes de alterar código

Sempre:
1. analisar impacto no Bedrock
2. verificar compatibilidade WordPress
3. evitar quebrar hooks existentes
4. manter backward compatibility

# Performance

- OPcache obrigatório
- Redis obrigatório
- Brotli habilitado quando disponível

Leia também:

- docs/INFRASTRUCTURE.md
- docs/SECURITY.md
