#!/bin/bash
set -e

# ---------------------------------------------------------------------------
# Inicializa o Bedrock no volume na primeira execução
# ---------------------------------------------------------------------------
if [ ! -f "/var/www/html/composer.json" ]; then
    echo ">>> [entrypoint] Copiando Bedrock para o volume..."
    cp -a /bedrock-base/. /var/www/html/
    chown -R www-data:www-data /var/www/html
    echo ">>> [entrypoint] Bedrock pronto."
fi

# ---------------------------------------------------------------------------
# Gera o .env do Bedrock a partir das variáveis de ambiente do Docker
# ---------------------------------------------------------------------------
WP_HOME_VAL="${WP_HOME:-http://localhost:8080}"
WP_SITEURL_VAL="${WP_HOME_VAL}/wp"

cat > /var/www/html/.env <<ENVEOF
DB_NAME=${DB_NAME:-wordpress}
DB_USER=${DB_USER:-wordpress}
DB_PASSWORD=${DB_PASSWORD:-wordpress}
DB_HOST=${DB_HOST:-mysql}
DB_PREFIX=${DB_PREFIX:-wp_}

WP_ENV=${WP_ENV:-development}
WP_HOME=${WP_HOME_VAL}
WP_SITEURL=${WP_SITEURL_VAL}

AUTH_KEY="${AUTH_KEY:-changeme-auth-key}"
SECURE_AUTH_KEY="${SECURE_AUTH_KEY:-changeme-secure-auth-key}"
LOGGED_IN_KEY="${LOGGED_IN_KEY:-changeme-logged-in-key}"
NONCE_KEY="${NONCE_KEY:-changeme-nonce-key}"
AUTH_SALT="${AUTH_SALT:-changeme-auth-salt}"
SECURE_AUTH_SALT="${SECURE_AUTH_SALT:-changeme-secure-auth-salt}"
LOGGED_IN_SALT="${LOGGED_IN_SALT:-changeme-logged-in-salt}"
NONCE_SALT="${NONCE_SALT:-changeme-nonce-salt}"
ENVEOF

chown www-data:www-data /var/www/html/.env
chmod 640 /var/www/html/.env

exec "$@"
