# =============================================================================
# Makefile — WordPress Bedrock Docker (multi-stage)
# =============================================================================
# Uso: make <target>
#
# Arquitetura:
#   WordPress core + Bedrock + vendor → DENTRO DA IMAGEM (docker build)
#   site/web/app/ (tema, plugins)     → VOLUME (montado no container)
#   .env                              → MONTADO em /var/www/html/.env
# =============================================================================

SHELL := /bin/bash

DC      := docker compose
DC_HML  := docker compose -f docker-compose.yml -f docker-compose.hml.yml
ENV_DEV := .env
ENV_HML := .env.hml

GREEN  := \033[0;32m
YELLOW := \033[1;33m
CYAN   := \033[0;36m
RESET  := \033[0m

.DEFAULT_GOAL := help

# =============================================================================
# SETUP
# =============================================================================

.PHONY: composer-lock
composer-lock: ## Gera/atualiza docker/php/composer.lock via container Docker
	@echo -e "$(CYAN)📦 Gerando composer.lock via Docker...$(RESET)"
	@COMPOSER_DIR="$$(cd docker/php && pwd)"; \
	docker run --rm \
		-v "$$COMPOSER_DIR:/app" \
		composer:2.7 update \
		--no-scripts \
		--no-interaction \
		--no-progress \
		--prefer-dist
	@echo -e "$(GREEN)✅ composer.lock gerado em docker/php/composer.lock$(RESET)"
	@echo -e "$(YELLOW)👉 Commit o arquivo e rode: make build$(RESET)"

.PHONY: install
install: ## Setup completo DEV (primeira vez)
	@chmod +x scripts/setup.sh scripts/generate-salts.sh
	@bash scripts/setup.sh

.PHONY: check-env
check-env:
	@[ -f "$(ENV_DEV)" ] || { cp .env.example $(ENV_DEV); \
		echo -e "$(YELLOW)⚠️  .env criado — edite antes de continuar$(RESET)"; }

.PHONY: salts
salts: ## Regenera WordPress salts no .env
	@bash scripts/generate-salts.sh $(ENV_DEV)

.PHONY: hml-salts
hml-salts: ## Regenera salts no .env.hml
	@bash scripts/generate-salts.sh $(ENV_HML)

# =============================================================================
# DEV — Build e containers
# =============================================================================

.PHONY: build
build: check-env ## Builda a imagem (instala Bedrock + composer dentro da imagem)
	@echo -e "$(CYAN)🔨 Buildando imagem PHP (Bedrock via Composer)...$(RESET)"
	@$(DC) --env-file $(ENV_DEV) build
	@echo -e "$(GREEN)✅ Imagem buildada!$(RESET)"

.PHONY: rebuild
rebuild: ## Rebuild sem cache
	@echo -e "$(CYAN)🔨 Rebuild sem cache...$(RESET)"
	@$(DC) --env-file $(ENV_DEV) build --no-cache
	@$(MAKE) up

.PHONY: up
up: check-env ## Sobe ambiente DEV
	@echo -e "$(CYAN)🐳 Subindo ambiente DEV...$(RESET)"
	@$(DC) --env-file $(ENV_DEV) up -d
	@echo -e "$(GREEN)✅ DEV online!$(RESET)"
	@echo -e "  WP:      http://localhost:$$(grep NGINX_HTTP_PORT $(ENV_DEV) | cut -d= -f2 || echo 8080)"
	@echo -e "  Admin:   http://localhost:$$(grep NGINX_HTTP_PORT $(ENV_DEV) | cut -d= -f2 || echo 8080)/wp/wp-admin/"
	@echo -e "  Mailhog: http://localhost:8025"

.PHONY: down
down: ## Para ambiente DEV
	@$(DC) --env-file $(ENV_DEV) down

.PHONY: restart
restart: ## Reinicia containers DEV
	@$(DC) --env-file $(ENV_DEV) restart

.PHONY: logs
logs: ## Logs de todos os serviços
	@$(DC) --env-file $(ENV_DEV) logs -f

.PHONY: logs-php
logs-php: ## Logs do PHP-FPM
	@$(DC) --env-file $(ENV_DEV) logs -f php

.PHONY: logs-nginx
logs-nginx: ## Logs do Nginx
	@$(DC) --env-file $(ENV_DEV) logs -f nginx

.PHONY: ps
ps: ## Lista containers em execução
	@$(DC) --env-file $(ENV_DEV) ps

# =============================================================================
# HML
# =============================================================================

.PHONY: hml-install
hml-install: ## Setup completo HML
	@chmod +x scripts/setup.sh scripts/generate-salts.sh
	@bash scripts/setup.sh --env hml

.PHONY: hml-build
hml-build: ## Builda imagem HML (sem Xdebug, OPcache agressivo)
	@echo -e "$(CYAN)🔨 Buildando imagem HML...$(RESET)"
	@$(DC_HML) --env-file $(ENV_HML) build

.PHONY: hml-rebuild
hml-rebuild: ## Rebuild HML sem cache
	@$(DC_HML) --env-file $(ENV_HML) build --no-cache
	@$(MAKE) hml-up

.PHONY: hml-up
hml-up: ## Sobe ambiente HML
	@echo -e "$(CYAN)🐳 Subindo ambiente HML...$(RESET)"
	@$(DC_HML) --env-file $(ENV_HML) up -d
	@echo -e "$(GREEN)✅ HML online!$(RESET)"

.PHONY: hml-down
hml-down: ## Para ambiente HML
	@$(DC_HML) --env-file $(ENV_HML) down

.PHONY: hml-restart
hml-restart: ## Reinicia containers HML
	@$(DC_HML) --env-file $(ENV_HML) restart

.PHONY: hml-logs
hml-logs: ## Logs HML
	@$(DC_HML) --env-file $(ENV_HML) logs -f

.PHONY: hml-deploy
hml-deploy: ## Deploy HML: git pull + rebuild + up + wp update
	@echo -e "$(CYAN)🚀 Deploy HML...$(RESET)"
	@git pull origin main
	@$(MAKE) hml-rebuild
	@$(DC_HML) --env-file $(ENV_HML) exec php wp core update --allow-root || true
	@$(DC_HML) --env-file $(ENV_HML) exec php wp plugin update --all --allow-root || true
	@echo -e "$(GREEN)✅ Deploy HML concluído!$(RESET)"

# =============================================================================
# Shells
# =============================================================================

.PHONY: shell
shell: ## Shell bash no container PHP (DEV)
	@$(DC) --env-file $(ENV_DEV) exec php bash

.PHONY: hml-shell
hml-shell: ## Shell bash no container PHP (HML)
	@$(DC_HML) --env-file $(ENV_HML) exec php bash

.PHONY: shell-nginx
shell-nginx: ## Shell no container Nginx
	@$(DC) --env-file $(ENV_DEV) exec nginx sh

# =============================================================================
# WP-CLI
# =============================================================================

.PHONY: wp
wp: ## Executa WP-CLI (ex: make wp CMD="plugin list")
	@$(DC) --env-file $(ENV_DEV) exec php wp --allow-root $(CMD)

.PHONY: hml-wp
hml-wp: ## Executa WP-CLI em HML (ex: make hml-wp CMD="cache flush")
	@$(DC_HML) --env-file $(ENV_HML) exec php wp --allow-root $(CMD)

.PHONY: wp-install
wp-install: ## Instala WordPress (cria tabelas e admin)
	@$(DC) --env-file $(ENV_DEV) exec php wp core install \
		--allow-root \
		--url=$$(grep WP_HOME $(ENV_DEV) | cut -d= -f2) \
		--title="WordPress Site" \
		--admin_user=admin \
		--admin_email=admin@localhost.local \
		--skip-email \
		--prompt=admin_password

.PHONY: wp-cache-flush
wp-cache-flush: ## Limpa cache Redis/objeto
	@$(DC) --env-file $(ENV_DEV) exec php wp cache flush --allow-root

.PHONY: wp-search-replace
wp-search-replace: ## Search-replace de URLs (OLD= NEW=)
	@$(DC) --env-file $(ENV_DEV) exec php wp search-replace \
		'$(OLD)' '$(NEW)' --allow-root --report-changed-only

# =============================================================================
# Banco de dados
# =============================================================================

.PHONY: db-connect
db-connect: ## Abre MySQL CLI (DEV)
	@$(DC) --env-file $(ENV_DEV) exec mysql mysql \
		-u$$(grep ^DB_USER $(ENV_DEV) | cut -d= -f2) \
		-p$$(grep ^DB_PASSWORD $(ENV_DEV) | cut -d= -f2) \
		$$(grep ^DB_NAME $(ENV_DEV) | cut -d= -f2)

.PHONY: db-export
db-export: ## Exporta dump → backups/dump_YYYY-MM-DD.sql.gz
	@mkdir -p backups
	@FILENAME="backups/dump_$$(date +%Y-%m-%d_%H%M%S).sql.gz"; \
	$(DC) --env-file $(ENV_DEV) exec mysql mysqldump \
		-u$$(grep ^DB_USER $(ENV_DEV) | cut -d= -f2) \
		-p$$(grep ^DB_PASSWORD $(ENV_DEV) | cut -d= -f2) \
		$$(grep ^DB_NAME $(ENV_DEV) | cut -d= -f2) | gzip > $$FILENAME; \
	echo -e "$(GREEN)✅ Backup: $$FILENAME$(RESET)"

.PHONY: db-import
db-import: ## Importa dump (FILE=backups/dump.sql.gz)
	@[ -n "$(FILE)" ] || { echo "Uso: make db-import FILE=caminho.sql.gz"; exit 1; }
	@zcat $(FILE) | $(DC) --env-file $(ENV_DEV) exec -T mysql mysql \
		-u$$(grep ^DB_USER $(ENV_DEV) | cut -d= -f2) \
		-p$$(grep ^DB_PASSWORD $(ENV_DEV) | cut -d= -f2) \
		$$(grep ^DB_NAME $(ENV_DEV) | cut -d= -f2)
	@echo -e "$(GREEN)✅ Banco importado!$(RESET)"

.PHONY: db-reset
db-reset: ## ⚠️  Apaga e recria banco (DEV)
	@read -p "⚠️  Apaga o banco. Confirma? [y/N] " c; [ "$$c" = "y" ] || exit 1
	@$(DC) --env-file $(ENV_DEV) exec mysql mysql \
		-uroot -p$$(grep ^MYSQL_ROOT_PASSWORD $(ENV_DEV) | cut -d= -f2) \
		-e "DROP DATABASE IF EXISTS $$(grep ^DB_NAME $(ENV_DEV) | cut -d= -f2); \
		    CREATE DATABASE $$(grep ^DB_NAME $(ENV_DEV) | cut -d= -f2) \
		    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
	@echo -e "$(GREEN)✅ Banco recriado!$(RESET)"

# =============================================================================
# Utilitários
# =============================================================================

.PHONY: validate
validate: ## Valida sintaxe dos compose files
	@$(DC) config --quiet && echo -e "$(GREEN)✅ DEV compose válido$(RESET)"
	@$(DC_HML) config --quiet && echo -e "$(GREEN)✅ HML compose válido$(RESET)"

.PHONY: prune
prune: ## Remove containers/volumes/imagens não usados ⚠️
	@read -p "⚠️  Remove dados. Confirma? [y/N] " c; [ "$$c" = "y" ] || exit 1
	@docker system prune -af --volumes

.PHONY: help
help: ## Exibe esta ajuda
	@echo ""
	@echo -e "$(CYAN)╔══════════════════════════════════════════╗$(RESET)"
	@echo -e "$(CYAN)║   WordPress Bedrock Docker — Comandos    ║$(RESET)"
	@echo -e "$(CYAN)╚══════════════════════════════════════════╝$(RESET)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  $(GREEN)%-22s$(RESET) %s\n", $$1, $$2}'
	@echo ""
