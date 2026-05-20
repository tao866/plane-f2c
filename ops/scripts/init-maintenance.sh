#!/usr/bin/env bash
set -Eeuo pipefail

RELEASE_TAG="${1:-v1.3.1}"
UPSTREAM_URL="${UPSTREAM_URL:-https://github.com/makeplane/plane.git}"

cd "$(git rev-parse --show-toplevel)"

if ! git remote get-url upstream >/dev/null 2>&1; then
  git remote add upstream "$UPSTREAM_URL"
fi

# Plane has branch names that differ only by case. This keeps macOS fetches stable.
git config --unset-all remote.upstream.fetch >/dev/null 2>&1 || true
git config --add remote.upstream.fetch '+refs/heads/preview:refs/remotes/upstream/preview'
git config --add remote.upstream.fetch '+refs/heads/master:refs/remotes/upstream/master'
git config rerere.enabled true

git fetch upstream --tags --prune
git checkout -B custom/prod "$RELEASE_TAG"

echo "Ready on custom/prod at $RELEASE_TAG"
