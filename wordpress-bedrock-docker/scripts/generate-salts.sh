#!/usr/bin/env bash
# Gera WordPress auth keys/salts e injeta no .env com segurança
# Uso: ./scripts/generate-salts.sh [env_file]
# Usa Python para evitar problemas de escaping com caracteres especiais

set -euo pipefail

ENV_FILE="${1:-.env}"

if [ ! -f "$ENV_FILE" ]; then
    echo "Arquivo $ENV_FILE não encontrado."
    exit 1
fi

python3 - "$ENV_FILE" << 'PYEOF'
import sys, os, re, secrets, string

env_file = sys.argv[1]

SALT_KEYS = [
    "AUTH_KEY", "SECURE_AUTH_KEY", "LOGGED_IN_KEY", "NONCE_KEY",
    "AUTH_SALT", "SECURE_AUTH_SALT", "LOGGED_IN_SALT", "NONCE_SALT",
]

ALPHABET = string.ascii_letters + string.digits + "!@#%^&*()-_=+[]{}|;:,.<>?"

def generate_salt(length=64):
    return ''.join(secrets.choice(ALPHABET) for _ in range(length))

with open(env_file, 'r') as f:
    content = f.read()

for key in SALT_KEYS:
    salt = generate_salt()
    # Substitui a linha existente ou adiciona ao final
    pattern = rf'^{key}=.*$'
    new_line = f"{key}='{salt}'"
    if re.search(pattern, content, re.MULTILINE):
        content = re.sub(pattern, new_line, content, flags=re.MULTILINE)
    else:
        content += f"\n{new_line}"

with open(env_file, 'w') as f:
    f.write(content)

print(f"✅ {len(SALT_KEYS)} salts gerados em {env_file}")
PYEOF
