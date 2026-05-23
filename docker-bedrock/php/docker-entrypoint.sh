#!/bin/sh
set -e

if [ ! -f /var/www/html/web/wp-config.php ]; then
  echo "📦 Copiando Bedrock para o volume..."
  cp -R /opt/bedrock/* /var/www/html/
  chown -R www-data:www-data /var/www/html
fi

exec "$@"
