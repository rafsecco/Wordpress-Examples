#!/usr/bin/env bash
# =============================================================================
# setup.sh — Setup inicial do projeto WordPress Bedrock Docker
# =============================================================================
# Uso: ./scripts/setup.sh [--env dev|hml]
#
# O que este script faz:
#   1. Verifica dependências (Docker, Git, curl)
#   2. Cria e configura o .env
#   3. Gera WordPress salts
#   4. Builda as imagens (Bedrock instalado DENTRO da imagem via multi-stage)
#   5. Sobe os containers
#   6. Instala WordPress (tabelas + usuário admin)
#   7. Ativa Redis Object Cache
# =============================================================================

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
ENV_TARGET="dev"

while [[ $# -gt 0 ]]; do
    case $1 in
        --env) ENV_TARGET="$2"; shift 2 ;;
        *) echo "Uso: $0 [--env dev|hml]"; exit 1 ;;
    esac
done

log_info()    { echo -e "${CYAN}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC}   $1"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC}  $1"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

echo -e "${CYAN}"
echo "╔══════════════════════════════════════════════════╗"
echo "║   WordPress Bedrock — Setup (multi-stage Docker) ║"
echo "║   Ambiente: $(printf '%-37s' "$ENV_TARGET")║"
echo "╚══════════════════════════════════════════════════╝"
echo -e "${NC}"

# -----------------------------------------------------------------------------
check_deps() {
    log_info "Verificando dependências..."
    for dep in docker git curl python3; do
        command -v "$dep" &>/dev/null || log_error "$dep não encontrado. Instale e tente novamente."
    done
    docker compose version &>/dev/null || log_error "Docker Compose v2 não encontrado."
    log_success "Dependências OK."
}

# -----------------------------------------------------------------------------
setup_env() {
    local env_file env_example
    if [ "$ENV_TARGET" = "hml" ]; then
        env_file="$ROOT_DIR/.env.hml"; env_example="$ROOT_DIR/.env.hml.example"
    else
        env_file="$ROOT_DIR/.env"; env_example="$ROOT_DIR/.env.example"
    fi

    if [ ! -f "$env_file" ]; then
        [ -f "$env_example" ] || log_error "$env_example não encontrado."
        log_info "Copiando $env_example → $(basename "$env_file")"
        cp "$env_example" "$env_file"
        log_warn "⚠️  Edite o $(basename "$env_file") antes de continuar!"
        read -r -p "Pressione ENTER após editar..."
    else
        log_success "$(basename "$env_file") já existe."
    fi
}

# -----------------------------------------------------------------------------
generate_salts() {
    log_info "Gerando WordPress salts..."
    local env_file="$ROOT_DIR/.env"
    [ "$ENV_TARGET" = "hml" ] && env_file="$ROOT_DIR/.env.hml"
    bash "$ROOT_DIR/scripts/generate-salts.sh" "$env_file"
}

# -----------------------------------------------------------------------------
build_images() {
    cd "$ROOT_DIR"
    local env_file="--env-file .env"
    [ "$ENV_TARGET" = "hml" ] && env_file="--env-file .env.hml"

    log_info "Buildando imagens Docker (instala Bedrock via Composer — pode demorar)..."
    if [ "$ENV_TARGET" = "hml" ]; then
        docker compose -f docker-compose.yml -f docker-compose.hml.yml $env_file build
    else
        docker compose $env_file build
    fi
    log_success "Imagens buildadas!"
}

# -----------------------------------------------------------------------------
start_containers() {
    cd "$ROOT_DIR"
    local env_file="--env-file .env"
    [ "$ENV_TARGET" = "hml" ] && env_file="--env-file .env.hml"
    local dc="docker compose"
    [ "$ENV_TARGET" = "hml" ] && dc="docker compose -f docker-compose.yml -f docker-compose.hml.yml"

    log_info "Subindo containers..."
    $dc $env_file up -d

    log_info "Aguardando MySQL ficar pronto..."
    local retries=30
    local root_pass
    root_pass=$(grep "^MYSQL_ROOT_PASSWORD=" "$ROOT_DIR/${env_file##*-f }" 2>/dev/null \
        | cut -d= -f2 | tr -d "'" || echo "root_secret")

    until docker compose exec mysql mysqladmin ping -h localhost -uroot \
          -p"${root_pass}" --silent 2>/dev/null; do
        retries=$((retries - 1))
        [ $retries -le 0 ] && { log_warn "MySQL demorou. Verifique: make logs"; break; }
        echo -n "."; sleep 2
    done
    echo ""
    log_success "Containers rodando!"
}

# -----------------------------------------------------------------------------
install_wordpress() {
    cd "$ROOT_DIR"
    local env_file_path=".env"
    [ "$ENV_TARGET" = "hml" ] && env_file_path=".env.hml"

    if docker compose --env-file "$env_file_path" exec php \
       wp core is-installed --allow-root 2>/dev/null; then
        log_success "WordPress já instalado."
        return
    fi

    log_info "Instalando WordPress..."
    local wp_home admin_pass
    wp_home=$(grep "^WP_HOME=" "$ROOT_DIR/$env_file_path" | cut -d= -f2 | tr -d "'")
    admin_pass=$(python3 -c "import secrets,string; \
        print(''.join(secrets.choice(string.ascii_letters+string.digits) for _ in range(16)))")

    docker compose --env-file "$env_file_path" exec php \
        wp core install \
        --allow-root \
        --url="$wp_home" \
        --title="WordPress Site" \
        --admin_user="admin" \
        --admin_password="$admin_pass" \
        --admin_email="admin@example.com" \
        --skip-email

    # Ativa Redis Object Cache
    docker compose --env-file "$env_file_path" exec php \
        wp plugin activate redis-cache --allow-root 2>/dev/null || true
    docker compose --env-file "$env_file_path" exec php \
        wp redis enable --allow-root 2>/dev/null || true

    echo ""
    echo -e "${GREEN}╔══════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║           WordPress Instalado!               ║${NC}"
    echo -e "${GREEN}╠══════════════════════════════════════════════╣${NC}"
    echo -e "${GREEN}║  Site:    $wp_home${NC}"
    echo -e "${GREEN}║  Admin:   $wp_home/wp/wp-admin/${NC}"
    echo -e "${GREEN}║  Usuário: admin${NC}"
    echo -e "${GREEN}║  Senha:   $admin_pass${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════════╝${NC}"
    echo ""
    log_warn "Anote a senha acima!"
}

# -----------------------------------------------------------------------------
main() {
    check_deps
    setup_env
    generate_salts
    build_images
    start_containers
    install_wordpress
}

main "$@"
