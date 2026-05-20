#!/usr/bin/env bash
set -Eeuo pipefail

TAG="${1:-}"

if [ -z "$TAG" ]; then
  echo "Usage: $0 <custom-tag>"
  echo "Example: $0 tao-v1.3.1-1"
  exit 64
fi

cd "$(git rev-parse --show-toplevel)"

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Working tree is not clean. Commit or stash your changes first."
  exit 1
fi

git checkout custom/prod
git tag -a "$TAG" -m "$TAG"

cat <<MSG
Created tag $TAG.

Push with:
  git push origin custom/prod $TAG
MSG
