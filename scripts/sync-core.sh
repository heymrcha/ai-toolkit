#!/usr/bin/env bash
# 공통 지침의 핵심 영역을 제품 저장소 AGENTS.md로 동기화한다.
#
# 원본: ai-toolkit/instructions/AGENTS.md의 <!-- core:begin ... --> ~ <!-- core:end -->
# 대상: <제품 경로>/AGENTS.md의 같은 영역 (영역 안쪽만 바꾸고 나머지는 그대로 둔다)
#
# 사용법:
#   scripts/sync-core.sh <제품 경로>          # 동기화
#   scripts/sync-core.sh <제품 경로> --check  # 차이만 보여 주고 바꾸지 않음 (차이가 있으면 종료 코드 1)
#
# 대상에 영역 표시가 없거나 여러 개면 중단한다. 기존 제품 지침을 임의로 덮어쓰지 않기 위해서다.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="$ROOT/instructions/AGENTS.md"

if [[ $# -lt 1 || $# -gt 2 || ( $# -eq 2 && "$2" != "--check" ) ]]; then
  echo "사용법: $0 <제품 경로> [--check]" >&2
  exit 2
fi

TARGET="$1/AGENTS.md"
MODE="${2:-sync}"

[[ -f "$TARGET" ]] || { echo "대상 파일이 없습니다: $TARGET" >&2; exit 2; }

# 원본 버전: 핵심 영역이 바뀐 마지막 커밋. 커밋되지 않은 수정이 있으면 표시한다.
version="$(git -C "$ROOT" log -1 --format=%h -- instructions/AGENTS.md 2>/dev/null || echo unknown)"
if ! git -C "$ROOT" diff --quiet HEAD -- instructions/AGENTS.md 2>/dev/null; then
  version="$version+미커밋"
fi

python3 -I - "$SOURCE" "$TARGET" "$MODE" "$version" <<'PY'
import difflib, re, sys

source_path, target_path, mode, version = sys.argv[1:5]
BEGIN = re.compile(r'^<!-- core:begin\b.*-->\s*$')
END = re.compile(r'^<!-- core:end -->\s*$')

def find_block(lines, path):
    begins = [i for i, l in enumerate(lines) if BEGIN.match(l)]
    ends = [i for i, l in enumerate(lines) if END.match(l)]
    if len(begins) != 1 or len(ends) != 1 or begins[0] > ends[0]:
        sys.exit(f"핵심 영역 표시가 없거나 올바르지 않습니다 (begin {len(begins)}개, end {len(ends)}개): {path}")
    return begins[0], ends[0]

src = open(source_path, encoding='utf-8').read().splitlines(keepends=True)
sb, se = find_block(src, source_path)
inner = src[sb + 1:se]
# 앞뒤 빈 줄을 정리하고 원본 버전 주석을 붙인다
while inner and not inner[0].strip():
    inner.pop(0)
while inner and not inner[-1].strip():
    inner.pop()
body = [f"<!-- core-source: ai-toolkit {version} -->\n", "\n"] + inner + ["\n"]

tgt = open(target_path, encoding='utf-8').read().splitlines(keepends=True)
tb, te = find_block(tgt, target_path)
new = tgt[:tb + 1] + body + tgt[te:]

# 버전 주석만 다른 경우는 차이로 보지 않는다
def strip_version(lines):
    return [l for l in lines if not l.startswith('<!-- core-source:')]

if strip_version(new) == strip_version(tgt):
    print(f"변경 없음: {target_path}")
    sys.exit(0)

diff = difflib.unified_diff(tgt, new, fromfile=f"{target_path} (현재)", tofile=f"{target_path} (동기화 후)")
if mode == "--check":
    sys.stdout.writelines(diff)
    print(f"\n동기화가 필요합니다: {target_path}")
    sys.exit(1)

open(target_path, 'w', encoding='utf-8').writelines(new)
print(f"동기화했습니다: {target_path} (원본 {version})")
PY
