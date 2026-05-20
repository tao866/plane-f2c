#!/usr/bin/env bash
set -Eeuo pipefail

INSTALL_DIR="${1:-}"
BACKUP_DIR="${2:-}"
ENV_FILE="$INSTALL_DIR/plane.env"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/lib-compose.sh"

env_get() {
  local key="$1"
  awk -F= -v key="$key" '$1 == key { sub(/^[^=]*=/, ""); gsub(/^"|"$/, ""); print; exit }' "$ENV_FILE"
}

if [ -z "$INSTALL_DIR" ] || [ -z "$BACKUP_DIR" ]; then
  echo "Usage: CONFIRM_RESTORE=1 $0 <install-dir> <backup-dir>"
  exit 64
fi

if [ "${CONFIRM_RESTORE:-}" != "1" ]; then
  echo "Refusing to restore without CONFIRM_RESTORE=1."
  exit 1
fi

if [ ! -f "$ENV_FILE" ]; then
  echo "Missing $ENV_FILE."
  exit 1
fi

PROJECT_NAME="$(env_get COMPOSE_PROJECT_NAME)"
PROJECT_NAME="${PROJECT_NAME:-plane-f2c}"

cd "$INSTALL_DIR"
read -r -a COMPOSE_BIN <<<"$(compose_bin)"
COMPOSE=("${COMPOSE_BIN[@]}" -p "$PROJECT_NAME" --env-file "$ENV_FILE" -f docker-compose.yml -f docker-compose.override.yml)

"${COMPOSE[@]}" down

for volume in uploads redisdata rabbitmq_data proxy_config proxy_data; do
  if [ -f "$BACKUP_DIR/${volume}.tar.gz" ]; then
    docker volume create "${PROJECT_NAME}_${volume}" >/dev/null
    docker run --rm \
      -v "${PROJECT_NAME}_${volume}:/data" \
      -v "$BACKUP_DIR:/backup:ro" \
      alpine:3.20 sh -c "rm -rf /data/* && tar xzf /backup/${volume}.tar.gz -C /data"
  fi
done

echo "Volume restore completed. Restore postgres.sql manually if needed, then run deploy.sh."
