#!/usr/bin/env bash
# 외부 자산 업데이트 점검 (읽기 전용)
#
# sources.yaml에 SHA로 고정한 자산마다 원본 저장소의 최신 커밋·태그와 비교해
# 앞선 커밋 수, 바뀐 파일 수, 실행되는 파일(Hook·MCP·스크립트)의 변경을 요약한다.
# 설치나 설정은 바꾸지 않는다. 원본은 임시 폴더에 받고 끝나면 지운다.
#
# 사용법:
#   scripts/check-updates.sh              # tier2-pinned, tier3-batch 전체
#   scripts/check-updates.sh tier2-pinned # 특정 등급만
#
# tier1-auto(공식 marketplace 자동 업데이트)와 local은 비교하지 않는다.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCES="$ROOT/sources.yaml"
FILTER="${1:-}"

if [[ -n "$FILTER" && "$FILTER" != "tier2-pinned" && "$FILTER" != "tier3-batch" ]]; then
  echo "등급은 tier2-pinned 또는 tier3-batch만 지정할 수 있습니다." >&2
  exit 2
fi

for cmd in git ruby; do
  command -v "$cmd" >/dev/null || { echo "$cmd 명령이 필요합니다." >&2; exit 2; }
done

WORK="$(mktemp -d "${TMPDIR:-/tmp}/check-updates.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

# 실행되거나 실행 동작을 바꿀 수 있는 파일. 이 파일이 바뀌면 수동 검토 대상이다.
EXEC_PATTERN='(^|/)hooks(/|\.json$)|(^|/)\.mcp\.json$|\.(sh|bash|zsh|py|js|mjs|cjs|ts|rb)$|(^|/)package(-lock)?\.json$|(^|/)plugin\.json$|(^|/)marketplace\.json$'

# sources.yaml → "구역|이름|저장소|SHA|등급"을 \x1f로 구분 (같은 저장소·SHA는 한 번만)
# 탭은 bash read가 연속 구분자를 하나로 합쳐 빈 칸이 사라지므로 쓰지 않는다.
entries="$(ruby -ryaml -e '
  d = YAML.load_file(ARGV[0])
  seen = {}
  d.each do |section, list|
    next unless list.is_a?(Array)
    list.each do |e|
      next unless e.is_a?(Hash)
      tier = e["tier"].to_s
      next unless %w[tier2-pinned tier3-batch].include?(tier)
      key = [e["repo"], e["sha"]]
      next if e["repo"] && e["sha"] && seen[key]
      seen[key] = true
      puts [section, e["name"], e["repo"].to_s, e["sha"].to_s, tier].join("\x1f")
    end
  end
' "$SOURCES")"

echo "외부 자산 업데이트 점검 ($(date '+%Y-%m-%d %H:%M'))"
echo "기준: $SOURCES"
echo

needs_review=0
no_sha=()

while IFS=$'\x1f' read -r section name repo sha tier; do
  [[ -z "${section:-}" ]] && continue
  [[ -n "$FILTER" && "$tier" != "$FILTER" ]] && continue

  label="$name [$section, $tier]"
  if [[ -z "$repo" || -z "$sha" ]]; then
    no_sha+=("$label")
    continue
  fi

  dir="$WORK/$(echo "$repo" | tr '/' '_')-${sha:0:7}"
  if ! git clone --quiet --filter=blob:none --no-checkout "https://github.com/$repo.git" "$dir" 2>/dev/null; then
    echo "■ $label"
    echo "  저장소를 받지 못했습니다: $repo"
    echo
    continue
  fi

  echo "■ $label"
  echo "  저장소: $repo"

  if ! git -C "$dir" cat-file -e "$sha^{commit}" 2>/dev/null; then
    echo "  [주의] 고정한 SHA ${sha:0:7}가 원본 기본 브랜치 이력에 없습니다 (강제 push 또는 삭제 가능성)."
    echo
    needs_review=1
    continue
  fi

  head="$(git -C "$dir" rev-parse HEAD)"
  pinned_tag="$(git -C "$dir" tag --points-at "$sha" | head -1)"
  latest_tag="$(git -C "$dir" tag --sort=-v:refname | head -1)"
  ahead="$(git -C "$dir" rev-list --count "$sha..$head")"

  echo "  고정: ${sha:0:7}${pinned_tag:+ ($pinned_tag)}"
  echo "  최신: ${head:0:7} (기본 브랜치), 최신 태그 ${latest_tag:-없음}"

  if [[ "$ahead" == "0" ]]; then
    echo "  상태: 최신 상태입니다."
    echo
    continue
  fi

  # 비교 대상: 최신 태그가 고정 SHA보다 새로우면 태그, 아니면 기본 브랜치
  target="$head"; target_label="기본 브랜치"
  if [[ -n "$latest_tag" ]] && [[ "$latest_tag" != "$pinned_tag" ]] \
     && git -C "$dir" merge-base --is-ancestor "$sha" "$latest_tag^{commit}" 2>/dev/null; then
    target="$(git -C "$dir" rev-parse "$latest_tag^{commit}")"; target_label="태그 $latest_tag"
  fi

  changed="$(git -C "$dir" diff --name-only "$sha" "$target")"
  changed_count="$(printf '%s\n' "$changed" | grep -c . || true)"
  exec_changed="$(printf '%s\n' "$changed" | grep -E "$EXEC_PATTERN" || true)"
  target_ahead="$(git -C "$dir" rev-list --count "$sha..$target")"

  echo "  상태: 기본 브랜치가 ${ahead}커밋 앞서 있습니다."
  echo "  비교: 고정 → $target_label (${target_ahead}커밋, 파일 ${changed_count}개 변경)"
  if [[ -n "$exec_changed" ]]; then
    needs_review=1
    echo "  [검토 필요] 실행되는 파일이 바뀌었습니다:"
    printf '%s\n' "$exec_changed" | head -20 | sed 's/^/    - /'
    extra=$(( $(printf '%s\n' "$exec_changed" | grep -c .) - 20 ))
    (( extra > 0 )) && echo "    ... 외 ${extra}개"
  else
    echo "  실행되는 파일 변경 없음 (문서만 바뀜)"
  fi
  echo "  변경 내역: https://github.com/$repo/compare/${sha:0:12}...${target:0:12}"
  echo
done <<< "$entries"

if (( ${#no_sha[@]} > 0 )); then
  echo "■ SHA가 기록되지 않아 비교하지 못한 자산"
  printf '  - %s\n' "${no_sha[@]}"
  echo
fi

if (( needs_review )); then
  echo "결과: 실행 파일 변경 또는 이력 문제가 있는 자산이 있습니다. 업데이트 전에 검토하세요."
else
  echo "결과: 실행 파일이 바뀐 자산은 없습니다."
fi
echo "업데이트는 이 스크립트가 하지 않습니다. 검토 후 sources.yaml의 install 명령으로 진행하고 SHA를 갱신하세요."
