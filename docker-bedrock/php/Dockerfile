FROM php:8.4-fpm-alpine

RUN apk add --no-cache \
  icu-libs \
  libzip \
  mariadb-client \
  oniguruma

RUN apk add --no-cache --virtual .build-deps \
  $PHPIZE_DEPS \
  icu-dev \
  libzip-dev \
  mariadb-dev

RUN docker-php-ext-configure intl \
  && docker-php-ext-install \
  pdo pdo_mysql mysqli intl zip opcache

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /opt/bedrock
RUN composer create-project roots/bedrock .
RUN composer require wpackagist-plugin/elementor

# Script de bootstrap
COPY docker-entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

WORKDIR /var/www/html
ENTRYPOINT ["/entrypoint.sh"]
CMD ["php-fpm"]
