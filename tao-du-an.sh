#!/usr/bin/env bash
# Tạo dự án Argent mới: bash tao-du-an.sh <project-slug>
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
TPL="$ROOT/.agent/templates/project"
GH_USER="H3boyro"

SLUG="${1:-}"
if [ -z "$SLUG" ]; then
  echo "Cách dùng: bash tao-du-an.sh <project-slug>   (ví dụ: bash tao-du-an.sh quan-ly-kho)"
  exit 1
fi
if ! printf '%s' "$SLUG" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$'; then
  echo "Lỗi: tên dự án chỉ gồm chữ thường không dấu, số và dấu gạch ngang (vd: quan-ly-kho)."
  exit 1
fi

DEST="$ROOT/projects/$SLUG"
if [ -e "$DEST" ]; then
  echo "Lỗi: dự án '$SLUG' đã tồn tại tại $DEST"
  exit 1
fi

DATE="$(date +%Y-%m-%d)"
CVERSION="$(grep -m1 'Phiên bản:' "$ROOT/.agent/CONSTITUTION.md" | sed -E 's/.*Phiên bản:\*\* *//')"

mkdir -p "$DEST/.agent" "$DEST/docs"

# Thay biến trong file mẫu (tương thích macOS và Linux)
subst() { # in ra stdout
  sed -e "s/{{SLUG}}/$SLUG/g" -e "s/{{DATE}}/$DATE/g" -e "s/{{CVERSION}}/$CVERSION/g" "$1"
}
render() { # $1 = nguồn, $2 = đích
  subst "$1" > "$2"
}

render "$TPL/.agent/STATE.json"        "$DEST/.agent/STATE.json"
render "$TPL/.agent/HANDOFF.md"        "$DEST/.agent/HANDOFF.md"
for f in 01-PRD.md 02-ARCHITECTURE.md 03-TASKS.md OPEN_QUESTIONS.md 04-RELEASE-REPORT.md; do
  render "$TPL/docs/$f" "$DEST/docs/$f"
done

# Bản sao Hiến pháp + Model để repo dự án tự đủ luật khi clone riêng
cp "$ROOT/.agent/CONSTITUTION.md" "$DEST/.agent/CONSTITUTION.md"
cp "$ROOT/.agent/MODELS.md"       "$DEST/.agent/MODELS.md"

# AGENTS.md = hướng dẫn dự án + toàn văn Hiến pháp (Antigravity, Codex đọc file này)
{ subst "$TPL/AGENTS.header.md"; cat "$ROOT/.agent/CONSTITUTION.md"; } > "$DEST/AGENTS.md"
echo "@AGENTS.md" > "$DEST/CLAUDE.md"   # Claude Code
echo "@AGENTS.md" > "$DEST/GEMINI.md"   # Gemini CLI

cat > "$DEST/.gitignore" <<'EOF'
.env
.env.*
!.env.example
node_modules/
__pycache__/
.venv/
dist/
build/
.DS_Store
EOF

cat > "$DEST/.env.example" <<'EOF'
# Chỉ ghi TÊN biến và giá trị MẪU. Giá trị thật để trong .env (không commit).
# VI_DU_API_KEY=thay-bang-gia-tri-that
EOF

cat > "$DEST/README.md" <<EOF
# $SLUG

Dự án thuộc Argent. Repo: https://github.com/$GH_USER/$SLUG

- Yêu cầu: docs/01-PRD.md
- Kiến trúc: docs/02-ARCHITECTURE.md
- Task: docs/03-TASKS.md
- Trạng thái hiện tại: .agent/STATE.json
EOF

cd "$DEST"
git init -q -b main 2>/dev/null || { git init -q; git checkout -q -b main; }
git add -A
git commit -q -m "chore: khởi tạo dự án $SLUG theo Argent (Hiến pháp v$CVERSION)"
git remote add origin "https://github.com/$GH_USER/$SLUG.git"

echo ""
echo "✅ Đã tạo dự án: $DEST"
echo "   Hiến pháp: v$CVERSION | Nhánh: main | Remote: github.com/$GH_USER/$SLUG"
echo ""

if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  printf "Tạo repo riêng tư %s/%s trên GitHub và đẩy lên ngay? (y/N) " "$GH_USER" "$SLUG"
  read -r ans || ans=""
  if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
    git remote remove origin
    gh repo create "$GH_USER/$SLUG" --private --source . --remote origin --push
    echo "✅ Đã tạo và đẩy repo: https://github.com/$GH_USER/$SLUG"
    exit 0
  fi
fi

echo "Bước tiếp theo để đưa lên GitHub:"
echo "  1. Tạo repo RỖNG tên '$SLUG' tại https://github.com/new (không tick README/.gitignore)"
echo "  2. Chạy:  cd \"$DEST\" && git push -u origin main"
