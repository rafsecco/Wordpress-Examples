docker compose down -v
docker compose build --no-cache
docker compose up -d

http://localhost:8080

🧪 Checklist rápido

Dentro do Nginx:
docker exec -it wp_nginx ls /var/www/html/web


docker exec -it wp_php php -m | grep mysqli
