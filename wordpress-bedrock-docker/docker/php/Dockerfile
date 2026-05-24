# =============================================================================
# Multi-stage build — WordPress Bedrock
# =============================================================================
# Stage 1 (builder): instala Bedrock + dependências via Composer
# Stage 2 (runtime): PHP-FPM com o Bedrock já instalado na imagem
#
# O que fica NA IMAGEM:  WordPress core, vendor/, Bedrock scaffolding
# O que fica NO VOLUME:  site/web/app/ (seu tema, plugins e mu-plugins)
# =============================================================================

ARG PHP_VERSION=8.3

# -----------------------------------------------------------------------------
# Stage 1: Builder — Composer + Bedrock install
# -----------------------------------------------------------------------------
FROM composer:2.7 AS builder

WORKDIR /bedrock

# Copia composer.json e lock primeiro (aproveita cache do Docker)
COPY composer.json composer.lock ./

# Instala dependências de produção
RUN composer install \
    --no-dev \
    --no-scripts \
    --no-progress \
    --no-interaction \
    --prefer-dist \
    --optimize-autoloader

# Copia configuração do Bedrock
COPY bedrock-config/ ./config/

# Garante que a estrutura base do web/app existe
RUN mkdir -p web/app/uploads web/app/themes web/app/plugins web/app/mu-plugins

# Cria wp-config.php e index.php do Bedrock
RUN cat > web/wp-config.php << 'WPCONFIG'
<?php
/** Bootstraps Bedrock */
require_once dirname(__DIR__) . '/vendor/autoload.php';
require_once dirname(__DIR__) . '/config/application.php';
require_once ABSPATH . 'wp-settings.php';
WPCONFIG

RUN cat > web/index.php << 'WPINDEX'
<?php
/** WordPress entry point para Bedrock */
define('WP_USE_THEMES', true);
require(dirname(__FILE__) . '/wp/wp-blog-header.php');
WPINDEX

# -----------------------------------------------------------------------------
# Stage 2: Runtime — PHP-FPM com extensões e Bedrock instalado
# -----------------------------------------------------------------------------
FROM php:${PHP_VERSION}-fpm-alpine AS runtime

LABEL maintainer="your-team@example.com"
LABEL description="PHP-FPM + WordPress Bedrock (multi-stage)"

ARG APP_ENV=development

# Dependências do sistema (inclui phpize_deps para compilar extensões PECL)
RUN apk add --no-cache \
    bash \
    curl \
    git \
    unzip \
    zip \
    libzip-dev \
    libpng-dev \
    libjpeg-turbo-dev \
    libwebp-dev \
    freetype-dev \
    icu-dev \
    oniguruma-dev \
    libxml2-dev \
    imagemagick \
    imagemagick-dev \
    shadow \
    mysql-client \
    less \
    fcgi \
    linux-headers \
    $PHPIZE_DEPS

# Extensões PHP
RUN docker-php-ext-configure gd \
        --with-freetype \
        --with-jpeg \
        --with-webp \
    && docker-php-ext-install -j$(nproc) \
        gd \
        mysqli \
        pdo \
        pdo_mysql \
        zip \
        intl \
        mbstring \
        xml \
        soap \
        opcache \
        exif \
        bcmath

RUN pecl channel-update pecl.php.net \
    && pecl install redis \
    && docker-php-ext-enable redis

RUN pecl install imagick && docker-php-ext-enable imagick

# Xdebug apenas em DEV
RUN if [ "$APP_ENV" = "development" ]; then \
        pecl install xdebug && docker-php-ext-enable xdebug; \
    fi

# WP-CLI
RUN curl -sO https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

# Configurações PHP e FPM
COPY php.ini      /usr/local/etc/php/conf.d/custom.ini
COPY php-fpm.conf /usr/local/etc/php-fpm.d/www.conf
COPY healthcheck.sh /usr/local/bin/healthcheck
RUN chmod +x /usr/local/bin/healthcheck

# Ajusta UID do www-data para compatibilidade com host Linux
RUN usermod -u 1000 www-data && groupmod -g 1000 www-data

# Copia Bedrock + WordPress instalados pelo stage builder
COPY --from=builder --chown=www-data:www-data /bedrock /var/www/html

WORKDIR /var/www/html

# Permissões: uploads precisa ser gravável (será sobreposto por volume)
RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html/web/app

EXPOSE 9000

HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD /usr/local/bin/healthcheck

USER www-data
CMD ["php-fpm"]
