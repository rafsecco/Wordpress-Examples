# Projeto WordPress Bedrock

## Stack

- WordPress Bedrock
- Docker Compose
- PHP 8.3
- Nginx
- MySQL 8
- Xdebug
- VS Code

## Estrutura

- O Bedrock NÃO existe no host. Ele é clonado dentro do container PHP.
- Temas ficam em `/app/themes`
- Plugins ficam em `/app/plugins`
- mu-Plugins ficam em `/app/mu-plugins`
- uploads ficam em `/app/uploads`
- Outros arquivos que precisam estar no ambiente do bedrock em `/app`

## Regras importantes

- Nunca editar arquivos do core WordPress
- Nunca editar `/site/web/wp`
- Preferir hooks e filters WordPress
- Sempre usar escaping:
  - esc_html
  - esc_attr
  - wp_kses_post
- Seguir WordPress Coding Standards
- Priorizar funções nativas WP
- Evitar queries SQL diretas

## Docker

- Containers:
  - nginx
  - php
  - mysql
  - redis

## Xdebug

- Porta 9003
- pathMappings:
  `/var/www/html -> ${workspaceFolder}/site`

## Front-end

- Assets do tema ficam em:
  `assets/`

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
