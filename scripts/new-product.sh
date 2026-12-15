#!/usr/bin/env bash
# 템플릿으로 새 제품 저장소를 만든다.
#
# 사용법:
#   scripts/new-product.sh <제품명>
#
# 하는 일: ~/My-Product/<제품명>/에 templates/product를 복사하고, 제품명을 채우고,
#          핵심 지침을 동기화하고, git init과 커밋 이메일(noreply) 설정 후 첫 커밋을 만든다.
# 하지 않는 일: GitHub 원격 생성, push, 의존성 설치, Plugin 설치.
#
# 폴더가 이미 있으면 중단한다. 기존 저장소에는 sync-core.sh만 쓴다.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="$ROOT/templates/product"
PRODUCTS_DIR="${PRODUCTS_DIR:-$HOME/My-Product}"
COMMIT_EMAIL="24947897+heymrcha@users.noreply.github.com"

if [[ $# -ne 1 ]]; then
  echo "사용법: $0 <제품명>" >&2
  exit 2
fi

NAME="$1"
if [[ ! "$NAME" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
  echo "제품명은 영문 소문자, 숫자, 하이픈만 쓸 수 있습니다: $NAME" >&2
  exit 2
fi

DEST="$PRODUCTS_DIR/$NAME"
if [[ -e "$DEST" ]]; then
  echo "이미 있습니다. 덮어쓰지 않고 중단합니다: $DEST" >&2
  exit 1
fi

mkdir -p "$PRODUCTS_DIR"
cp -R "$TEMPLATE" "$DEST"
# 템플릿 지침 파일은 ai-toolkit 안에서 자동 로딩되지 않도록 *.template.md로 보관한다
mv "$DEST/AGENTS.template.md" "$DEST/AGENTS.md"
mv "$DEST/CLAUDE.template.md" "$DEST/CLAUDE.md"
mkdir -p "$DEST/docs/adr" "$DEST/docs/diagrams"
touch "$DEST/docs/adr/.gitkeep" "$DEST/docs/diagrams/.gitkeep"

# 제품명 채우기
python3 -I - "$DEST/AGENTS.md" "$NAME" <<'PY'
import sys
path, name = sys.argv[1:3]
s = open(path, encoding='utf-8').read().replace('{{PRODUCT_NAME}}', name)
open(path, 'w', encoding='utf-8').write(s)
PY

"$ROOT/scripts/sync-core.sh" "$DEST"

git -C "$DEST" init -q -b main
git -C "$DEST" config user.email "$COMMIT_EMAIL"
git -C "$DEST" add -A
git -C "$DEST" commit -q -m "제품 저장소 초기화 (ai-toolkit 템플릿)"

echo
echo "만들었습니다: $DEST"
echo "커밋 이메일: $(git -C "$DEST" config user.email)"
echo
echo "다음 할 일:"
echo "  1. AGENTS.md의 제품 개요, 기술 스택과 명령, 핵심 비즈니스 로직을 채운다."
echo "  2. 필요한 프로젝트 범위 Plugin이 있으면 ai-toolkit/docs/product-setup.md 절차로 설치한다."
echo "  3. GitHub 원격 생성과 push는 공개 범위를 정한 뒤 따로 진행한다."
echo "  4. Codex로 이 저장소를 고치려면 ~/.codex/config.toml 신뢰 목록에 저장소 경로를 추가한다(product-setup.md 참고)."
