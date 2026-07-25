#!/usr/bin/env bash
#
# Sync the vendored pyplejd library from a checkout of the pyplejd fork.
#
# The pyplejd fork repository (https://github.com/leiklier/pyplejd) is the
# source of truth for the library. This integration vendors a copy of that
# package into custom_components/plejd/pyplejd/ so that Home Assistant runs the
# forked library directly (a plain `pyplejd @ git+...` requirement would be
# considered "already satisfied" by an installed upstream pyplejd and never
# upgraded).
#
# Usage:
#   scripts/sync_vendor.sh /path/to/pyplejd/checkout [git-ref]
#
# If a git ref (tag/branch/commit) is given, the checkout is switched to it
# first. Example:
#   scripts/sync_vendor.sh ../pyplejd v0.22.0-fork.2
#
set -euo pipefail

SRC_REPO="${1:?Usage: sync_vendor.sh <pyplejd-checkout> [git-ref]}"
REF="${2:-}"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="$REPO_ROOT/custom_components/plejd/pyplejd"
SRC_PKG="$SRC_REPO/pyplejd"

if [[ ! -d "$SRC_PKG" ]]; then
  echo "error: $SRC_PKG not found (is $SRC_REPO a pyplejd checkout?)" >&2
  exit 1
fi

if [[ -n "$REF" ]]; then
  git -C "$SRC_REPO" checkout "$REF"
fi

SRC_COMMIT="$(git -C "$SRC_REPO" rev-parse HEAD)"

rm -rf "$DEST"
mkdir -p "$DEST"
# Copy the package tree, excluding Python caches.
( cd "$SRC_PKG" && find . -type d -name __pycache__ -prune -o -type f -print ) \
  | while read -r f; do
      mkdir -p "$DEST/$(dirname "$f")"
      cp "$SRC_PKG/$f" "$DEST/$f"
    done

echo "Vendored pyplejd from $SRC_REPO @ $SRC_COMMIT into $DEST"
echo "Remember to commit the result."
