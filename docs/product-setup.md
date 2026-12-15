# 제품 저장소 시작과 관리

제품 저장소는 `~/My-Product/<제품명>/`에 하나씩 독립된 Git 저장소로 둔다. 상위 `~/My-Product/`의 지침은 자동으로 읽힌다고 가정하지 않는다.

## 새 제품 만들기

```bash
~/ai-toolkit/scripts/new-product.sh <제품명>
```

- 템플릿(`templates/product/`)을 복사하고, 핵심 지침을 동기화하고, `git init`과 첫 커밋을 만든다.
- 커밋 이메일은 GitHub noreply 주소로 저장소마다 설정한다.
- GitHub 원격 생성과 push는 하지 않는다. 공개 범위(public/private)를 정한 뒤 따로 진행한다.
- Codex 신뢰 목록에는 추가하지 않는다. Codex로 이 저장소에서 파일을 고치려면 `~/.codex/config.toml`에 저장소 루트를 정확한 경로로 추가한다. 신뢰는 하위 폴더로 이어지지 않으므로 `~/My-Product`나 홈 폴더를 등록하지 않는다. 신뢰하지 않은 저장소에서 Codex는 읽기 전용으로 시작하고, 저장소의 `.codex/` 설정과 Hook을 읽지 않는다.

  ```toml
  [projects."/Users/<사용자>/My-Product/<제품명>"]
  trust_level = "trusted"
  ```

만든 뒤 `AGENTS.md`에서 채울 것:

1. 제품 개요와 저장소 공개 범위
2. 기술 스택과 명령 (에이전트가 검증할 때 쓰는 기준)
3. 핵심 비즈니스 로직의 기능과 경로 (교차 검증 필수 대상)

## 파일 역할

템플릿에서는 `AGENTS.template.md`, `CLAUDE.template.md`로 보관한다. ai-toolkit에서 작업할 때 템플릿이 지침으로 자동 로딩되지 않게 하기 위해서이며, `new-product.sh`가 복사하면서 이름을 바꾼다.

| 파일 | 역할 |
|---|---|
| `AGENTS.md` | 제품 지침 원본. Claude Code와 Codex가 함께 읽는다 |
| `CLAUDE.md` | `@AGENTS.md`와 Claude 전용 영역(Harness 기록 등)만 둔다 |
| `.github/pull_request_template.md` | 교차 검증 결과를 PR에 기록하는 칸 |
| `.gitignore` | 비밀정보, 개인 로컬 설정, 빌드 산출물 제외 |
| `docs/` | 시스템 문서, `adr/`(결정 기록), `diagrams/` |

## 핵심 지침 동기화

`AGENTS.md`의 `core:begin`~`core:end`는 ai-toolkit 공통 지침의 핵심 영역(커뮤니케이션, 교차 검증, 보안)을 복사한 것이다. 클라우드 세션은 로컬 전역 지침을 읽지 못하므로 저장소 안에 둔다. 직접 고치지 않는다.

공통 지침의 핵심 영역을 바꾼 뒤:

```bash
~/ai-toolkit/scripts/sync-core.sh ~/My-Product/<제품명> --check   # 차이 확인
~/ai-toolkit/scripts/sync-core.sh ~/My-Product/<제품명>           # 반영
```

반영한 뒤 제품 저장소에서 커밋한다. 로컬에서는 같은 규칙이 전역 지침과 제품 지침에서 두 번 읽히지만 내용이 같아 충돌하지 않는다.

## 기존 저장소에 적용하기

이미 있는 저장소에는 `new-product.sh`를 쓰지 않는다.

1. 기존 `AGENTS.md`, `CLAUDE.md`, 팀 지침을 확인하고, 바꿀 부분과 영향을 사용자에게 먼저 보고한다. 기존 지침은 임의로 지우지 않는다.
2. 승인을 받으면 `AGENTS.md`에 아래 두 줄을 넣고 `sync-core.sh`를 실행한다.
   ```
   <!-- core:begin (ai-toolkit에서 동기화되는 영역. 직접 수정하지 않는다.) -->
   <!-- core:end -->
   ```
3. `CLAUDE.md`만 있는 저장소는 내용을 `AGENTS.md`로 옮기고 `CLAUDE.md`를 `@AGENTS.md`로 바꿀지 사용자와 정한다.

## 프로젝트 범위 Plugin 설치 (예: app-stack)

전역에 두지 않은 Plugin이 특정 제품에만 필요할 때 쓴다.

1. 제품 스택이 Plugin의 전제와 맞는지 먼저 확인한다. app-stack은 Next.js, Supabase, Clerk, Netlify를 전제로 한다.
2. 제품 저장소의 `.claude/settings.json`에 marketplace를 **전역과 같은 SHA로** 선언한다. SHA는 `~/ai-toolkit/sources.yaml`의 값을 쓴다. 다르면 marketplace source가 달라져 Plugin이 무시될 수 있다.
   ```json
   {
     "extraKnownMarketplaces": {
       "product-engineering": {
         "source": { "source": "github", "repo": "phuryn/product-engineering", "ref": "<sources.yaml의 sha>" },
         "autoUpdate": false
       }
     }
   }
   ```
3. 제품 저장소에서 설치한다.
   ```bash
   claude plugin install app-stack@product-engineering --scope project
   ```
4. 새 세션에서 로딩을 확인한다: `claude -p "ok" --debug-file <로그>` 후 로그에서 `is ignored|not loaded`가 없고 `Loaded N skills from plugin app-stack`이 있는지 본다.
5. `.claude/settings.json`을 커밋한다. 클라우드 세션도 이 선언을 쓴다.
6. 전역 SHA를 올리면 이 선언도 같이 올린다.

## 로컬 로딩 확인 방법

모델에게 어떤 지침이 적용 중인지 묻지 않고, 새 세션의 기록으로 확인한다.

- Claude Code: 대화형이면 `/memory`. headless면 제품 폴더에서 `command claude -p "ok"`를 실행한 뒤 `~/.claude/projects/<경로>/` 최신 jsonl의 `attachment.type == "instructions"` 항목에서 `files` 목록을 본다. `CLAUDE.md`와 import된 `AGENTS.md`가 있어야 한다. HTML 주석은 제거되어 기록되지 않는다.
- Codex: 제품 폴더에서 `codex exec "ok" </dev/null`을 실행한 뒤 `~/.codex/sessions/YYYY/MM/DD/` 최신 rollout에서 제품 제목과 `core-source: ai-toolkit <sha>`를 찾는다.

## 교차 검증 절차 (Claude Code 구현 → Codex 검증)

1. Claude Code가 브랜치에서 구현하고 PR을 만든다. PR 템플릿의 테스트 결과와 교차 검증 칸을 채운다. 테스트를 못 했으면 못 했다고 적는다.
2. 제품 폴더에서 Codex를 읽기 전용으로 실행해 PR 변경분을 검토한다.
   ```bash
   codex exec -s read-only -c memories.use_memories=false -o <결과 파일> "너는 이 PR의 교차 검증자다. 구현은 Claude Code가 했다. AGENTS.md의 교차 검증 규칙에 따라 'git diff main...<브랜치>'를 독립적으로 검토하라. (요구사항) 파일을 수정하지 말고 판정(통과/수정 필요), 검토 범위, 발견한 문제(심각도·근거 파일과 줄·제안), 확인하지 못한 것을 한국어 마크다운으로 출력하라." </dev/null
   ```
3. 결과를 PR 댓글로 남긴다: `gh pr comment <번호> --body-file <결과 파일>`
4. 차단·주요 문제는 고치고 같은 방식으로 재검증한 뒤 재검증 결과도 댓글로 남긴다.
5. PR 본문의 검증 결과와 조치 칸을 갱신한다. 검증이 통과해도 테스트가 없으면 병합 전에 사용자에게 보고한다.

## Harness 사용

- 대화형 세션에서 `/harness:harness`를 실행한다. `claude -p`에서는 `.claude/` 보호 경로 때문에 파일을 만들지 못한다.
- 결과는 `.claude/agents/`, `.claude/skills/`, `CLAUDE.md`의 `# Claude 전용` 영역, `.gitignore`의 `_workspace/`에만 남아야 한다. `AGENTS.md`를 고치려 하면 거절하고 이유를 확인한다.

## 클라우드 세션

- Claude Code on the web과 Codex Cloud는 저장소의 `AGENTS.md`, `CLAUDE.md`, `.claude/settings.json`만 읽는다고 보고 준비한다. 로컬의 `~/.claude`, `~/.codex`, symlink된 Skills는 쓸 수 없다.
- 8단계 검증 결과(2026-12-15, `heymrcha/sample`):
  - Claude Code on the web: 세션에서 `/memory`로 저장소의 `CLAUDE.md`와 `AGENTS.md`가 로딩되는 것을 사용자가 확인했다.
  - Codex Cloud: 적용 중인 지침을 보여 주는 공식 명령이 없어 동작으로 확인했다. 영어로 작업을 요청해도 응답과 커밋 메시지가 한국어였다(`AGENTS.md`의 커뮤니케이션 규칙이 반영됨).
- 확인 방법: Claude Code는 `/memory`를 쓴다. Codex Cloud는 영어로 작업을 요청해 응답이 한국어인지 보고, `git log -1 --format='%s%n%an <%ae>'`로 커밋 메시지와 작성자를 확인한다.
- 주의: Codex Cloud는 커밋 작성자를 GitHub 계정의 실제 이메일로 기록한다. 클라우드 작업 공간에는 저장소별 noreply 설정이 없기 때문이다. 대책: Codex Cloud 환경을 만들 때 시작 스크립트에 `git config --global user.email "24947897+heymrcha@users.noreply.github.com"`을 넣는다. 안전장치로 GitHub 계정의 이메일 비공개와 노출 push 차단을 켜 둔다.
