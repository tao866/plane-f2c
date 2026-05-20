#!/usr/bin/env bash
set -Eeuo pipefail

INSTALL_DIR="${1:-/opt/plane-f2c}"
BACKUP_ROOT="${2:-$INSTALL_DIR/backups}"
ENV_FILE="$INSTALL_DIR/plane.env"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/lib-compose.sh"

env_get() {
  local key="$1"
  awk -F= -v key="$key" '$1 == key { sub(/^[^=]*=/, ""); gsub(/^"|"$/, ""); print; exit }' "$ENV_FILE"
}

if [ ! -f "$ENV_FILE" ]; then
  echo "Missing $ENV_FILE."
  exit 1
fi

PROJECT_NAME="$(env_get COMPOSE_PROJECT_NAME)"
PROJECT_NAME="${PROJECT_NAME:-plane-f2c}"
POSTGRES_USER="$(env_get POSTGRES_USER)"
POSTGRES_USER="${POSTGRES_USER:-plane}"

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/$STAMP"
mkdir -p "$BACKUP_DIR"

cd "$INSTALL_DIR"
read -r -a COMPOSE_BIN <<<"$(compose_bin)"
COMPOSE=("${COMPOSE_BIN[@]}" -p "$PROJECT_NAME" --env-file "$ENV_FILE" -f docker-compose.yml -f docker-compose.override.yml)

"${COMPOSE[@]}" exec -T plane-db pg_dumpall -U "$POSTGRES_USER" > "$BACKUP_DIR/postgres.sql"

for volume in uploads redisdata rabbitmq_data proxy_config proxy_data; do
  docker run --rm \
    -v "${PROJECT_NAME}_${volume}:/data:ro" \
    -v "$BACKUP_DIR:/backup" \
    alpine:3.20 sh -c "cd /data && tar czf /backup/${volume}.tar.gz ."
done

cp "$ENV_FILE" "$BACKUP_DIR/plane.env"
cp "$INSTALL_DIR/docker-compose.yml" "$BACKUP_DIR/docker-compose.yml"
cp "$INSTALL_DIR/docker-compose.override.yml" "$BACKUP_DIR/docker-compose.override.yml"

echo "Backup completed: $BACKUP_DIR"
