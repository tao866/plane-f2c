#!/usr/bin/env bash
set -Eeuo pipefail

INSTALL_DIR="${1:-/opt/plane-f2c}"
ENV_FILE="$INSTALL_DIR/plane.env"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/lib-compose.sh"

env_get() {
  local key="$1"
  awk -F= -v key="$key" '$1 == key { sub(/^[^=]*=/, ""); gsub(/^"|"$/, ""); print; exit }' "$ENV_FILE"
}

if [ ! -f "$ENV_FILE" ]; then
  echo "Missing $ENV_FILE. Run ops/scripts/server-install.sh first."
  exit 1
fi

PROJECT_NAME="$(env_get COMPOSE_PROJECT_NAME)"
PROJECT_NAME="${PROJECT_NAME:-plane-f2c}"

cd "$INSTALL_DIR"

read -r -a COMPOSE_BIN <<<"$(compose_bin)"
COMPOSE=("${COMPOSE_BIN[@]}" -p "$PROJECT_NAME" --env-file "$ENV_FILE" -f docker-compose.yml -f docker-compose.override.yml)

"${COMPOSE[@]}" config >/dev/null
"${COMPOSE[@]}" pull
"${COMPOSE[@]}" up -d
"${COMPOSE[@]}" ps
