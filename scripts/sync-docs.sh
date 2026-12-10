#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$ROOT_DIR/docs"
DEST_DIR="$ROOT_DIR/stages/M7-portfolio/src/main/resources/static/docs"

FILES=(
  "enterprise-migration.md"
  "platform-compare.md"
  "interview-handbook.md"
  "production-readiness.md"
)

mkdir -p "$DEST_DIR"

for file in "${FILES[@]}"; do
  src="$SRC_DIR/$file"
  dest="$DEST_DIR/$file"
  if [[ -f "$src" ]]; then
    cp "$src" "$dest"
    echo "synced: $file"
  else
    echo "skip missing: $file" >&2
  fi
done

echo "docs synced to: $DEST_DIR"
