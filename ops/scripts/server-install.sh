#!/usr/bin/env bash
set -Eeuo pipefail

RELEASE="${1:-v1.3.1}"
INSTALL_DIR="${2:-/opt/plane-f2c}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

mkdir -p "$INSTALL_DIR"

curl -fsSL -o "$INSTALL_DIR/docker-compose.yml" "https://github.com/makeplane/plane/releases/download/${RELEASE}/docker-compose.yml"
curl -fsSL -o "$INSTALL_DIR/variables.env" "https://github.com/makeplane/plane/releases/download/${RELEASE}/variables.env"
install -m 0644 "$REPO_ROOT/ops/compose/docker-compose.override.yml" "$INSTALL_DIR/docker-compose.override.yml"

if [ ! -f "$INSTALL_DIR/plane.env" ]; then
  install -m 0600 "$REPO_ROOT/ops/compose/plane.env.example" "$INSTALL_DIR/plane.env"
  echo "Created $INSTALL_DIR/plane.env from template. Edit it before starting Plane."
else
  echo "Kept existing $INSTALL_DIR/plane.env."
fi

cat <<MSG
Installed Plane deployment files in $INSTALL_DIR.

Next:
  1. Edit $INSTALL_DIR/plane.env.
  2. Log in to GHCR if your images are private:
     docker login ghcr.io -u tao866
  3. Deploy:
     $REPO_ROOT/ops/scripts/deploy.sh $INSTALL_DIR
MSG
