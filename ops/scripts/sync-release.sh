#!/usr/bin/env bash
set -Eeuo pipefail

NEW_TAG="${1:-}"
OLD_TAG="${2:-}"

if [ -z "$NEW_TAG" ]; then
  echo "Usage: $0 <new-official-tag> [old-official-tag]"
  echo "Example: $0 v1.3.2 v1.3.1"
  exit 64
fi

cd "$(git rev-parse --show-toplevel)"

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Working tree is not clean. Commit or stash your changes first."
  exit 1
fi

git fetch upstream --tags --prune

if [ -z "$OLD_TAG" ]; then
  OLD_TAG="$(git describe --tags --match 'v[0-9]*' --abbrev=0 custom/prod)"
fi

git rev-parse "$NEW_TAG" >/dev/null
git rev-parse "$OLD_TAG" >/dev/null

SYNC_BRANCH="sync/${NEW_TAG}"
git checkout -B "$SYNC_BRANCH" custom/prod
git rebase --onto "$NEW_TAG" "$OLD_TAG"

cat <<MSG
Rebased custom changes from $OLD_TAG onto $NEW_TAG on branch $SYNC_BRANCH.

Next:
  1. Run checks and build the UI images.
  2. Merge $SYNC_BRANCH back to custom/prod.
  3. Tag with ops/scripts/release-tag.sh tao-${NEW_TAG}-1.
MSG
