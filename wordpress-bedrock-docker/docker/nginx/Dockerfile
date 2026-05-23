# =============================================================================
# Nginx para WordPress / Bedrock
# =============================================================================
FROM nginx:1.27-alpine

LABEL maintainer="your-team@example.com"
LABEL description="Nginx reverse proxy for WordPress Bedrock"

# Dependências
RUN apk add --no-cache curl

# Remove config padrão
RUN rm /etc/nginx/conf.d/default.conf

# Copia configurações
COPY nginx.conf /etc/nginx/nginx.conf
COPY wordpress.conf /etc/nginx/conf.d/wordpress.conf

# Logs
RUN ln -sf /dev/stdout /var/log/nginx/access.log \
    && ln -sf /dev/stderr /var/log/nginx/error.log

EXPOSE 80 443

HEALTHCHECK --interval=30s --timeout=10s --start-period=10s --retries=3 \
    CMD curl -fs http://localhost/nginx-health || exit 1

CMD ["nginx", "-g", "daemon off;"]
