# 의사결정 기록

docs/context/의 입력 문서 이후 대화에서 확정한 결정을 기록한다. 새 결정은 아래에 추가한다.

## 2026-12-14 ~ 15: 초기 설계

### 지침 체계
- 공통 지침의 단일 원본은 `instructions/AGENTS.md`다. `~/.claude/CLAUDE.md`는 `instructions/claude-global.md`(AGENTS.md import + Claude 전용 지침)를, `~/.codex/AGENTS.md`는 `instructions/AGENTS.md`를 가리키는 symlink다.
- 기존 지침은 계승하지 않고 백업 후 비활성화했다. 백업과 복구 방법: `~/ai-instructions-archive/2026-12-15/MANIFEST.md`
- Codex 전용 전역 지침은 당분간 두지 않는다. 필요해지면 생성 스크립트 방식으로 바꾼다.
- 클라우드는 로컬 전역 지침을 읽지 못하므로, AGENTS.md의 `core:begin`~`core:end`(커뮤니케이션, 교차 검증, 보안)를 제품 저장소로 스크립트 동기화한다.
- `~/.claude/rules/context7.md`는 유용하므로 유지한다. `sequential-thinking` Hook은 제거했다.
- Claude 자동 메모리와 Codex memories의 처리는 보류한다.
- `~/workspace/CLAUDE.md` 등 기존 저장소의 지침은 변경하지 않는다.
- Claude 전용 파일 이름은 `claude-global.md`다. macOS는 대소문자를 구분하지 않아 `claude.md`는 `CLAUDE.md`로 자동 로딩된다.

### 교차 검증
- 필수 대상과 절차는 `instructions/AGENTS.md`의 "교차 검증" 섹션을 따른다.
- 핵심 비즈니스 로직은 제품별 AGENTS.md에 기능과 경로로 명시한다.
- 검증은 병합 전 PR에서 하고 결과를 PR에 기록한다.

### 저장소와 자산
- `ai-toolkit`은 public 저장소다. 커밋 이메일은 GitHub noreply 주소를 쓴다.
- 외부 저장소는 `external/`에 clone(Git 제외)하고, 재현 정보는 `sources.yaml`에 둔다. 공식 Plugin 설치 방식이 있으면 우선한다.
- 라이선스가 없는 자산(design-gym)은 `local/`(Git 제외)에 두고 symlink로 연결한다.
- Harness v2.1.0은 공식 Plugin으로 Claude Code에만 설치하고 `92d9f1b`에 고정한다. 생성물은 제품 저장소에서 관리한다.
- Product Engineering은 전역 Plugin으로 설치하고 고정한다.
- 제품 저장소는 `~/My-Product/<제품명>/`에 `scripts/new-product.sh`로 만든다. 커밋 이메일은 ai-toolkit과 같은 noreply 주소이고, PR 템플릿에 교차 검증 기록 칸을 둔다. 템플릿 지침 파일은 ai-toolkit 안에서 자동 로딩되지 않도록 `*.template.md`로 보관한다. 절차: `docs/product-setup.md`
- PM Skills v2.3.0은 7개 Plugin을 Claude Code와 Codex 양쪽에 같은 SHA(`9af7bfd`)로 설치한다. `pm-ai-shipping`(이전 안내용 껍데기)과 `pm-toolkit`(제품 개발과 거리가 있음)은 제외한다. Product Engineering의 `product`와 이름이 같은 Skill 5개는 `product` 쪽을 우선한다.
- Skills for Real Engineers(`mattpocock/skills`)는 공식 Plugin 방식을 우선해 `external/` clone 대신 Plugin으로 설치한다. Claude Code는 공식 marketplace(tier1-auto, Anthropic 고정 SHA), Codex는 작성자 marketplace v1.3.2 고정(tier3-batch)이다. 두 도구의 버전이 조금 다를 수 있다.

### 외부 자산 업데이트 정책 (2026-12-15 변경)
- 처음 합의한 "모두 검토 후 수동"을 신뢰도 기반 3등급으로 바꿨다. 모두 수동은 혼자 운영할 때 검토가 밀려 보안 수정까지 놓치기 쉽기 때문이다.
  - tier1-auto: Anthropic/OpenAI 공식 marketplace. 자동 업데이트.
  - tier2-pinned: Hook·MCP·스크립트를 실행하는 외부 Plugin. 자동 업데이트 끔, 검토 후 수동.
  - tier3-batch: 문서형 Skills. SHA 고정, 월 1회 일괄 점검.
- `settings.json`의 `extraKnownMarketplaces`에 `autoUpdate`를 명시했다. 외부 marketplace에 `source.ref`(SHA)를 넣으면 기존 등록과 source가 달라져 Plugin이 로딩되지 않으므로, SHA 고정은 marketplace 재등록이 필요하다.
- 점검은 `scripts/check-updates.sh`로 한다. 읽기 전용이며, 실행되는 파일(Hook·MCP·스크립트·plugin.json 등)이 바뀐 자산을 "검토 필요"로 표시한다. 업데이트는 검토 후 수동으로 하고 `sources.yaml`의 SHA를 갱신한다.

## 2026-12-15: 8단계 로컬 검증 (`~/My-Product/sample`)

- Claude Code: 새 세션 기록에 전역 `CLAUDE.md`, 공통 `AGENTS.md`, `rules/context7.md`, 제품 `CLAUDE.md`, 제품 `AGENTS.md`가 로딩됨. 핵심 영역은 전역과 제품에서 두 번 읽힘(의도한 동작).
- Codex: 새 세션 rollout에 공통 지침, 제품 지침, `core-source: ai-toolkit 3fc5299`가 기록됨.
- app-stack 프로젝트 범위 설치: `docs/product-setup.md` 절차대로 같은 SHA 선언 후 설치하니 sample에서만 Skill 12개 로딩, 경고 0건. 다른 폴더에서는 로딩되지 않음. 검증 후 제거함.
- 발견: shrimp-task-manager MCP의 `DATA_DIR`이 상대 경로여서 세션을 시작한 폴더마다 `shrimp_data/`가 생긴다. 처리 방식은 별도로 정한다.
- shrimp-task-manager MCP는 사용하지 않으므로 사용자 범위에서 제거했다(설정은 보관소에 백업). 이후 새 세션에서 `shrimp_data/`가 생기지 않음을 확인했다. 기존 `shrimp_data/` 폴더는 지우지 않았다.
- 샘플 검증용 GitHub 비공개 저장소 `heymrcha/sample`을 만들었다. 검증 후 삭제 또는 보관을 정한다.
- Harness 검증(대화형, 저장소 규칙을 프롬프트로 알려 주지 않음): `.claude/agents/` 2개, `.claude/skills/` 3개를 만들고, `CLAUDE.md`는 `# Claude 전용` 영역 아래에만 호출 조건과 변경 이력을 추가했다. `AGENTS.md`는 바꾸지 않았고, `.gitignore`에는 `_workspace/`만 추가했다. 생성된 Skill은 `AGENTS.md`의 명령 표를 읽고, 고위험 변경은 PR에서 Codex 교차 검증을 받도록 안내한다. 템플릿 규칙만으로 의도대로 동작함을 확인했다.
- Harness는 대화형이 아닌 실행(`claude -p`)에서는 `.claude/` 보호 경로 때문에 파일을 만들지 못한다. 제품에서 Harness를 쓸 때는 대화형 세션에서 실행한다.
- 교차 검증 PR 흐름 검증 (`heymrcha/sample#1`, 병합 없이 닫음): Claude Code가 todos migration과 RLS를 구현하고 PR 템플릿을 채웠다. Codex(`codex exec -s read-only`)가 1차 검증에서 "테이블 권한이 기본 설정에 의존함(주요)"을 실제로 찾아냈고, 수정 후 재검증에서 통과했다. 두 결과 모두 PR 댓글로 남기고 본문에 조치를 기록했다. 절차는 `docs/product-setup.md`에 정리했다.
- 클라우드 지침 로딩 검증: Claude Code on the web은 `/memory`로 저장소 `CLAUDE.md`·`AGENTS.md` 로딩을 확인했다(사용자 확인). Codex Cloud는 영어 요청에도 한국어 응답과 한국어 커밋 메시지를 내서 저장소 `AGENTS.md`가 적용됨을 확인했다. 클라우드 커밋은 push하지 않았다.
- 발견(미결): Codex Cloud의 커밋 작성자 이메일이 noreply가 아니라 GitHub 계정의 실제 개인 이메일이다. public 저장소에서 Codex Cloud로 커밋하기 전에 대책을 정한다.
- 클라우드 커밋 이메일 대책(사용자 적용): Codex Cloud 환경 시작 스크립트에서 커밋 이메일을 noreply로 지정하고, GitHub 계정의 이메일 비공개와 노출 push 차단을 켰다. 새 클라우드 작업에서 작성자 이메일이 noreply로 기록되는 것을 확인했다(사용자 확인). 제품마다 Codex Cloud 환경을 만들 때 시작 스크립트를 같이 넣는다.
- `heymrcha/sample`은 다음 검증용으로 남긴다.
- 8단계 검증을 마쳤다.

## 2026-12-15: 권한 설정 정비

- Claude Code: `claude` alias의 `--allow-dangerously-skip-permissions`를 비활성화하고 `skipDangerousModePermissionPrompt`를 지웠다. `Shift+Tab` 실수로 확인 없이 모든 권한 검사를 끄는 상태에 들어가지 않게 하기 위해서다. 기본 모드 `auto`는 유지한다. 모든 검사를 꺼야 하면 `command claude --dangerously-skip-permissions`로 명시해 실행한다.
- Claude Code: `permissions.deny`에 인증정보 파일(`~/.ssh`, Codex 인증, Slack webhook, `~/.claude.json`, gh, Supabase)과 `.env`, `.env.*` 읽기 차단을 넣었다. auto 모드 분류기와 별개로 규칙으로 막는다. `.env.example`도 막히므로 필요하면 사용자가 직접 연다. 스크립트가 파일을 직접 여는 경우는 막지 못하므로 샌드박스(A3)를 따로 검토한다.
- Codex: `~/Downloads` 신뢰 항목을 지웠다. 내려받은 파일의 `.codex/` 설정과 Hook이 실행되지 않게 하기 위해서다.
- 새 세션 검증: 새 zsh에서 `claude`가 alias 없이 실행 파일로 잡히고, 새 Claude 세션이 `.env` 읽기를 권한 설정으로 거부했으며, Codex는 수정한 설정으로 정상 실행됐다.
- Codex: 홈 폴더 신뢰 항목도 지웠다. 의도해서 넣은 항목이 아니었고, 홈에서 Codex를 시작하면 홈 전체를 승인 없이 고칠 수 있었기 때문이다. 신뢰는 실제 작업 폴더에만 준다. 홈에서 신뢰를 다시 물으면 수락하지 않는다. 새 세션 검증: 홈에서 시작한 Codex 실행 기록의 sandbox가 `read-only`였다.
- 알려진 동작: `codex exec`를 표준 입력이 열린 상태로 실행하면 입력을 기다리며 멈출 수 있다. 스크립트에서는 `</dev/null`을 붙인다.

## 2026-12-15: 메모리 운용

- Claude Code 자동 메모리와 Codex 메모리는 켠 채로 둔다. 메모리는 개인 편의용 맥락이다. 규칙은 `AGENTS.md`에, 중요한 지식과 결정은 파일과 Git에 둔다. 메모리와 지침이 다르면 지침을 따르고, 메모리에서 필요한 내용을 발견하면 파일로 옮긴다.
- Codex 메모리 요약은 모든 세션에 자동으로 들어가고 개인 정보가 포함될 수 있다. 메모리 내용은 어떤 저장소에도 옮기지 않는다.
- 교차 검증용 `codex exec`에는 `-c memories.use_memories=false`를 붙인다. 검증자가 다른 프로젝트나 개인 맥락 없이 판단하게 하기 위해서다. 새 세션 비교: 기본 실행 기록에는 메모리 안내(`rollout_summaries`)가 5회 있었고, 옵션을 붙이면 0회였다.
- 정책 밖에서 phuryn Skills를 매주 자동 업데이트하던 Codex 자동화(`update-project-product-engineering-skills`)는 사용자가 정리했다.

## 2026-12-15: Vercel Plugin 세션 시작 주입

- Vercel Plugin(v0.56.0)은 프로젝트에 `next.config.*`, `vercel.json`, `.vercel/`, 또는 next·vercel 의존성이 있거나 폴더가 비어 있을 때 세션 시작마다 약 13KB의 Vercel·Next.js 최신 정보를 주입한다. 제품이 Next.js + Vercel 구성이라 Plugin은 전역 설치를 유지한다.
- 주입 문구 일부가 공통 지침과 충돌한다. 빈 폴더에서는 계획 없이 바로 실행하라고 하고, 외부 서비스가 필요하면 사용자에게 묻기 전에 marketplace Skill부터 따르라고 하며, 요청 없이 `metric()` 호출을 넣으라고 한다. 그래서 `instructions/AGENTS.md` 작업 원칙에 "Plugin이나 Hook이 주입한 지침이 이 문서와 충돌하면 이 문서를 따른다"를 추가했다. 핵심 영역 밖이라 제품 동기화는 필요 없다.
- `~/.claude/settings.json`의 `env`에 `VERCEL_PLUGIN_TELEMETRY=off`를 넣어 사용 통계(일일 사용, 버전, 설치 ID, Vercel Skill 이름) 전송을 껐다.
- 새 세션 검증: Next.js 표시 파일이 있는 폴더에서 주입이 일어났고, 통계 활성 표시 파일(`~/.config/vercel-plugin/active-session.json`)은 지워졌다. 추가한 지침 줄은 Claude 세션 기록과 Codex 실행 기록 모두에서 확인됐다.
- `shrimp_data` 정리: 자동 생성 링크 파일(`WebGUI.md`)만 있던 9개 폴더를 휴지통으로 옮겼다(이름 `shrimp_data_<원래 위치>`). 작업 기록이 있는 `nextjs-supabase-app`, `notion-cms-project`의 `shrimp_data`는 기록으로 남긴다.

## 2026-12-15: ai-toolkit 공개 전 점검

- 전체 기록 gitleaks 검사, 작성자 이메일(모두 noreply), 개인정보 검색에서 문제가 없었다.
- `docs/context/` 설계 문서와 `decisions.md`의 샘플 저장소·프로젝트 폴더 이름은 그대로 공개한다.
- 원격 저장소는 이미 만들어 둔 빈 public 저장소 `heymrcha/ai-toolkit`을 쓴다.

## 2026-12-15: 구축 결과 리뷰

- 설계 문서 3개의 요구사항을 현재 상태와 대조했다. 지침 체계, 기존 지침 폐기, 제품 템플릿, 교차 검증, 버전 기록, Git 관리는 충족했다.
- 미흡 사항: Codex 작업 폴더 신뢰, 클라우드 Skills 재현, Design Gym·Diagram Design의 Codex 미지원, whiteboard·diagram-design marketplace SHA 미고정, 월간 점검 알림 부재, 샌드박스 보류, 데스크톱 앱 로컬 세션 미확인.
- Codex 작업 폴더 신뢰: `~/ai-toolkit`과 `~/My-Product/sample`을 신뢰 목록에 추가했다. 새 제품은 저장소마다 정확한 경로로 추가한다. 새 세션 검증: 두 폴더는 `workspace-write`(네트워크 꺼짐), 신뢰하지 않은 `~/My-Product`는 `read-only`로 시작했다.
- Codex 공통 Skills: Diagram Design을 Codex에도 공식 Codex Plugin으로 설치하고 Claude Code와 같은 SHA(`8a6398c`)에 고정했다. Design Gym은 원본(`local/`)을 그대로 두고 `~/.agents/skills/design-gym`에 symlink를 걸었다. 새 Codex 세션의 Skill 목록에 `diagram-design:diagram-design`과 `design-gym`이 모두 나타났다.
- marketplace SHA 고정: Claude Code의 `devfast`(whiteboard, `5f6de15`)와 `diagram-design`(`8a6398c`), Codex의 `devfast`를 같은 SHA로 다시 등록했다. `marketplace update`를 실행해도 검토 없이 최신으로 바뀌지 않는다. 버전은 바뀌지 않았고, Codex whiteboard는 원래대로 비활성 상태를 유지했다. 새 세션 검증: Claude 경고 0건, diagram-design Skill 로딩, whiteboard MCP 연결 성공. Codex는 diagram-design만 노출되고 whiteboard는 노출되지 않았다.
- 월간 점검 알림: Google Calendar에 매월 첫째 월요일 09:30 반복 일정("ai-toolkit 외부 자산 월간 점검")을 만들었다. 설명에 `check-updates.sh` 실행부터 기록까지의 순서를 적었다. 공식 marketplace(tier1-auto)는 도구가 스스로 업데이트하므로 대상이 아니고, tier2-pinned와 tier3-batch는 이 점검이 없으면 갱신되지 않는다.

## 2026-12-16: Claude 샌드박스 시험 (`sample`)

- `sample/.claude/settings.local.json`(Git 제외)에만 샌드박스를 켰다. 쓰기는 저장소 폴더, 네트워크는 github.com·api.github.com·npm 레지스트리, 로컬 서버 허용, 인증정보 경로 읽기 차단.
- 새 세션 결과: 저장소 안 쓰기 허용, 홈 폴더 쓰기 차단, 인증 파일과 `~/.ssh` 읽기 차단, 허용 도메인 접속 성공, 그 밖의 도메인 차단, 인증이 필요한 `git fetch` 성공, 로컬 서버 성공.
- `gh`는 샌드박스 안에서 동작하지 않는다. 전역 `Read` 차단 규칙이 샌드박스에도 적용돼 `~/.config/gh/hosts.yml`을 못 읽고, 그 규칙을 빼도 macOS 샌드박스가 Go 도구의 인증서 검증을 막는다(`x509: OSStatus -26276`). 공식 권장대로 `excludedCommands: ["gh *"]`로 `gh`만 샌드박스 밖에서 실행하게 했고, 차단 규칙은 원래대로 되돌렸다.
- `gh` 예외는 `gh`로 시작하는 단독 명령에만 적용된다. `gh ... && ...`처럼 이어 붙이면 샌드박스 안에서 실행돼 실패하므로 `gh`는 따로 실행한다.
- 적용 범위(sample 유지, 제품 템플릿, 전역)는 사용 경험을 보고 정한다.

## 2026-12-16: 데스크톱 앱 로컬 세션 확인 (`sample`)

- 두 앱을 다시 시작한 뒤 `sample`을 Local로 열고 짧은 작업을 보냈다. 판단은 응답 내용이 아니라 세션 기록으로 했다.
- Claude 데스크톱 앱(Code 탭): 실행 주체 `claude-desktop`, 2.1.347(CLI와 같음). 전역 `CLAUDE.md`, `instructions/AGENTS.md`, sample의 `CLAUDE.md`·`AGENTS.md`가 모두 로드됐고 권한 모드는 `auto`였다. 샌드박스 안내가 주입돼 `settings.local.json`을 읽는 것도 확인했다. 실제 도메인 차단 동작은 시험하지 않았다.
- Codex 데스크톱 앱: 실행 주체 `Codex Desktop`, 앱 내장 0.178.0-alpha.5(터미널 CLI 0.177.4와 다름). 전역 지침과 sample AGENTS.md가 주입됐고, 신뢰 설정대로 `workspace-write`(네트워크 꺼짐)로 시작했다. Skill 목록에 `diagram-design`과 `design-gym`이 있었다.
- Codex 앱은 Worktree·Cloud 모드에서 작업 경로가 달라져 신뢰 설정이 적용되지 않으므로 로컬 작업은 Local로 연다.
- Codex 앱은 CLI와 별도 버전을 쓰므로 월간 점검 때 두 버전을 함께 기록한다.

## 2026-12-16: Serena MCP 버전 고정

- Serena는 claude.ai 계정 동기화로 설치된 공식 marketplace Plugin이지만, 실행 정의가 `uvx --from git+https://github.com/oraios/serena`라서 실제로는 외부 저장소의 main을 버전 고정 없이 받아 실행한다. 그래서 tier1-auto가 아니라 tier2-pinned로 분류한다.
- 처음에는 최신 릴리스 v2.1.0(`5e4f5cd`)으로 고정하려 했으나, 그동안 실행된 main이 남긴 `~/.serena/news_read.pkl`을 v2.1.0이 읽지 못해 시작에 실패했다. 그래서 그때까지 실행되던 main `15c49a3`(2.1.1.dev0)으로 고정했다.
- 적용: 동기화 Plugin `serena@synced`를 비활성화하고(`/plugin`에서 끈 것이 반영되지 않아 `claude plugin disable serena@synced --scope user`로 다시 끔), 사용자 범위 MCP 서버 `serena`를 `git+https://github.com/oraios/serena@15c49a3...`로 등록했다. 외부 원본(Plugin 정의)은 수정하지 않았다. `claude mcp list`에서 연결 성공을 확인했다.
- 재시작 후 확인: 동기화 Plugin은 비활성 상태를 유지했고, 도구가 `mcp__serena__*` 이름으로 노출됐다. 실행 중인 패키지의 설치 정보(direct_url.json)에서 커밋 `15c49a3`을 확인했고, 대시보드 탭은 열리지 않았다.
- 대시보드 탭이 세션마다 열리던 문제는 `~/.serena/serena_config.yml`의 `web_dashboard_open_on_launch: false`로 해결했다. 대시보드 자체는 켜 둔다.
