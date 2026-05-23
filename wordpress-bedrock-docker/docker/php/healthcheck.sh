#!/bin/sh
# Healthcheck para PHP-FPM via fastcgi
SCRIPT_NAME=/fpm-ping \
SCRIPT_FILENAME=/fpm-ping \
REQUEST_METHOD=GET \
cgi-fcgi -bind -connect /var/run/php-fpm/php-fpm.sock 2>/dev/null | grep -q "pong"
