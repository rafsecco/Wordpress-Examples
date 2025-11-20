## Pre-requisitos

PHP >= 8.1
Composer

## Atualize o arquivo .env para o docker compose

Execute o comando abaixo e edite o arquivo .env conforme necessário
```bash
mv .env.example .env
```


## Para rodar execute o comando do docker compose
```bash
docker compose -p docker-bedrock up -d
docker compose -p docker-bedrock --env-file my-site/.env up -d
docker compose -p docker-bedrock down
```

## Para instalar plugins via composer
```bash
composer require wpackagist-plugin/elementor
```


### Links Uteis

[Bedrock](https://roots.io/bedrock/)
[Trellis](https://roots.io/trellis/)
[wpackagist - Plugins composer](https://wpackagist.org/)
[WP-CLI](https://wp-cli.org/)
