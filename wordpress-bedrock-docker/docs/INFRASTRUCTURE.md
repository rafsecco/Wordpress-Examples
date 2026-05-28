## Ambiente

Servidor web utilizando:

* Nginx
* PHP-FPM
* WordPress
* Docker
* FastCGI
* Cache de arquivos estáticos
* Gzip
* Headers de segurança

---

# Objetivo

Executar WordPress em ambiente de produção com:

* alta performance
* segurança
* cache eficiente
* proteção contra brute force
* suporte a HTTPS
* otimização PHP-FPM

---

# Configuração atual do Nginx

```nginx
server {
    listen 80;
    server_name _;
    root /var/www/html/web;

    index index.php;
    charset utf-8;

    gzip on;
    gzip_types text/plain text/css application/json application/javascript
               text/xml application/xml image/svg+xml;

    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Referrer-Policy "no-referrer-when-downgrade" always;

    location / {
        try_files $uri $uri/ /index.php?$args;
    }

    location ~ \.php$ {
        try_files $uri =404;

        fastcgi_pass php:9000;

        fastcgi_param SCRIPT_FILENAME $realpath_root$fastcgi_script_name;

        include fastcgi_params;

        fastcgi_read_timeout 300;

        fastcgi_buffers 16 16k;
        fastcgi_buffer_size 32k;
    }

    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot|webp)$ {
        expires 30d;

        add_header Cache-Control "public, immutable";

        log_not_found off;
    }

    location ~ /\. {
        deny all;
    }

    location ~* ^/wp-content/uploads/.*\.php$ {
        deny all;
    }

    location = /xmlrpc.php {
        deny all;
    }

    location = /favicon.ico {
        log_not_found off;
        access_log off;
    }

    location = /robots.txt {
        log_not_found off;
        access_log off;
    }
}
```

---

# Requisitos obrigatórios para produção

## HTTPS

Implementar:

* TLS 1.2+
* HTTP/2
* redirect HTTP → HTTPS
* certificados Let's Encrypt

Exemplo:

```nginx
listen 443 ssl http2;
ssl_protocols TLSv1.2 TLSv1.3;
```

---

# Segurança

## Bloquear arquivos críticos

```nginx
location ~* /(wp-config.php|readme.html|license.txt) {
    deny all;
}
```

## Bloquear execução PHP em uploads

```nginx
location ~* ^/wp-content/uploads/.*\.php$ {
    deny all;
}
```

## Desativar XML-RPC

```nginx
location = /xmlrpc.php {
    deny all;
}
```

## Ocultar versão do Nginx

```nginx
server_tokens off;
```

---

# Performance

## FastCGI Cache

Objetivo:

* reduzir carga do PHP
* acelerar WordPress
* melhorar TTFB

Exemplo:

```nginx
fastcgi_cache_path /var/cache/nginx levels=1:2
keys_zone=WORDPRESS:100m inactive=60m;
```

## OPcache

Configuração recomendada:

```ini
opcache.enable=1
opcache.memory_consumption=256
opcache.max_accelerated_files=20000
opcache.validate_timestamps=0
```

## Redis Object Cache

Recomendado para:

* WooCommerce
* sites com alto tráfego
* consultas complexas

---

# Anti brute force

Aplicar rate limiting em:

* /wp-login.php
* /wp-admin
* xmlrpc.php

Exemplo:

```nginx
limit_req_zone $binary_remote_addr zone=login:10m rate=5r/m;
```

---

# Uploads

Limite recomendado:

```nginx
client_max_body_size 64M;
```

---

# Stack recomendada

Cloudflare
→ Nginx
→ FastCGI Cache
→ PHP-FPM + OPcache
→ Redis
→ MariaDB

---

# Observações

* WordPress deve rodar atrás de HTTPS
* PHP executado via PHP-FPM
* uploads PHP devem ser bloqueados
* assets devem possuir cache longo
* páginas WooCommerce não devem ser cacheadas
* gzip ou brotli devem estar habilitados

---

# Prioridades de implementação

1. HTTPS
2. FastCGI Cache
3. OPcache
4. Redis
5. Rate limiting
6. Proteção wp-login
7. Hardening WordPress
