#!/usr/bin/env bash
# Đồng bộ Hiến pháp + MODELS.md sang mọi dự án. Chỉ chạy SAU KHI chủ sở hữu đã xác nhận bản sửa.
# Cách dùng: bash dong-bo-luat.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
TPL="$ROOT/.agent/templates/project"
CVERSION="$(grep -m1 'Phiên bản:' "$ROOT/.agent/CONSTITUTION.md" | sed -E 's/.*Phiên bản:\*\* *//')"

[ -d "$ROOT/projects" ] || { echo "Chưa có dự án nào."; exit 0; }

for DEST in "$ROOT"/projects/*/; do
  [ -d "$DEST" ] || continue
  SLUG="$(basename "$DEST")"
  cp "$ROOT/.agent/CONSTITUTION.md" "$DEST/.agent/CONSTITUTION.md"
  cp "$ROOT/.agent/MODELS.md"       "$DEST/.agent/MODELS.md"
  { sed -e "s/{{SLUG}}/$SLUG/g" "$TPL/AGENTS.header.md"; cat "$ROOT/.agent/CONSTITUTION.md"; } > "$DEST/AGENTS.md"
  if [ -f "$DEST/.agent/STATE.json" ]; then
    sed -E "s/\"constitution_version\": *\"[^\"]*\"/\"constitution_version\": \"$CVERSION\"/" "$DEST/.agent/STATE.json" > "$DEST/.agent/STATE.json.tmp"
    mv "$DEST/.agent/STATE.json.tmp" "$DEST/.agent/STATE.json"
  fi
  echo "✅ $SLUG → Hiến pháp v$CVERSION (nhớ commit trên nhánh chore/dong-bo-luat-v$CVERSION của dự án)"
done
