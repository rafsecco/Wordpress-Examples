## Pre-requisitos

PHP >= 8.1
Composer

## Comandos para instalar o Bedrock

```bash
composer create-project roots/bedrock my-site
cd my-site
cp .env.example .env
# Edite o arquivo .env com as configurações do seu banco de dados e outras variaveis de ambiente
composer install
```

<!-- cp .env my-site/.env -->

## Para rodar execute o comando do docker compose

```bash
docker compose -p docker-bedrock up -d
docker compose -p docker-bedrock --env-file my-site/.env up -d
docker compose -p docker-bedrock down
```

### Links Uteis

[Bedrock](https://roots.io/bedrock/)
[Trellis](https://roots.io/trellis/)
[wpackagist - Plugins composer](https://wpackagist.org/)
[WP-CLI](https://wp-cli.org/)
