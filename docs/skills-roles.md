# Skills 역할 분담

전역에 설치된 Skills 가운데 역할이 겹치거나 헷갈리기 쉬운 것을 단계별로 나눈다. 같은 줄에서는 **주력**을 먼저 쓰고, **보조**는 주력이 다루지 않는 부분에만 쓴다. 한 작업에 주력과 보조를 동시에 실행하지 않는다.

설치 목록과 버전은 `../sources.yaml`을 따른다. 이 문서는 "언제 무엇을 쓰는가"만 다룬다.

## 도구별 사용 가능 범위

| 묶음 | Claude Code | Codex |
|---|---|---|
| PM Skills (`pm-*` 7종) | O | O (명령은 `source-command-*` Skill로 변환) |
| Skills for Real Engineers (`mattpocock-skills`) | O | O (직접 호출 전용 16개는 이름으로 호출) |
| Product Engineering (`product`, `ai-shipping`, `agent-teams`) | O | X |
| Diagram Design (`diagram-design`), Design Gym (`design-gym`) | O | O (Design Gym은 Claude 기준으로 쓰여 있고, 보고서 자동 열기는 Codex 샌드박스에서 막힐 수 있음) |
| Harness, feature-dev, frontend-design, skill-creator | O | X |
| 기본 명령 `/code-review`, `/security-review` | O | X (Codex는 자체 `/review`) |

Codex가 교차 검증을 맡을 때는 Codex에서 쓸 수 있는 Skill만 기준으로 삼는다.

## 단계별 주력과 보조

### 1. 발견과 전략

| 상황 | 주력 | 보조 |
|---|---|---|
| 아이디어가 만들 가치가 있는지 판단 | `product:propose` | `pm-product-discovery:discover` (가정 검증과 실험 설계까지 이어갈 때) |
| 시장 세분화, 첫 시장, 경쟁, 가치 제안, 성장 루프 | `product:*` (`market-segments`, `beachhead-segment`, `competitor-analysis`, `value-proposition`, `growth-loops`, `value-curve`) | 같은 이름의 `pm-*` 판은 Codex에서만 쓴다 |
| 전략 캔버스, 가격, 비즈니스 모델, 거시 환경 | `pm-product-strategy:*` | - |
| 계획이나 결정을 사용자와 문답으로 검증 | `mattpocock-skills:grilling` | - |
| 작성된 PRD·전략 문서의 가정을 공격 | `pm-execution:strategy-red-team` | `pm-execution:pre-mortem` (출시 위험 중심일 때) |

### 2. 요구사항과 명세

| 상황 | 주력 | 보조 |
|---|---|---|
| 제품 요구사항 문서(PRD) | `pm-execution:create-prd` | - |
| 사용자 스토리와 인수 조건 | `pm-execution:user-stories` | `job-stories`, `wwas` (형식을 지정받았을 때만) |
| 엔지니어링 명세와 작업 쪼개기 | `mattpocock-skills:to-spec` → `to-tickets` | 해당 저장소에 `setup-matt-pocock-skills`를 적용한 경우에만 쓴다 |
| 여러 세션에 걸친 큰 작업 계획 | `mattpocock-skills:wayfinder` | - |

`setup-matt-pocock-skills`는 `CLAUDE.md`가 있으면 거기에 섹션을 추가한다. 제품 저장소에서는 AGENTS.md에 쓰도록 지시한다.

### 3. 설계와 구조

| 상황 | 주력 | 보조 |
|---|---|---|
| 기능 설계와 구현 계획 | `feature-dev:feature-dev` | `mattpocock-skills:codebase-design` (모듈 경계와 인터페이스를 다듬을 때) |
| 용어 정리, 결정 기록(ADR) | `mattpocock-skills:domain-modeling` | - |
| 설계 질문을 버리는 시제품으로 확인 | `mattpocock-skills:prototype` | - |
| 제품 전용 에이전트·Skill 구성 | `harness:harness` | `harness:evolve` (운영 피드백 반영) |
| 구조와 흐름 시각화 | `diagram-design:diagram-design` | 자주 바뀌는 문서는 Mermaid |
| UI의 시각적 방향 | `frontend-design:frontend-design` | - |

### 4. 구현과 테스트

| 상황 | 주력 | 보조 |
|---|---|---|
| 테스트 먼저 작성하며 구현 | `mattpocock-skills:tdd` | - |
| 테스트 실행, 수정 검증, 불안정한 테스트, 검증 관문 | `ai-shipping:test-harness` | - |
| 어떤 테스트가 빠졌는지 도출 | `ai-shipping:derive-tests` | `pm-execution:test-scenarios` (기획 문서에서 시나리오를 뽑을 때) |
| 어려운 버그와 성능 저하 진단 | `mattpocock-skills:diagnosing-bugs` | - |
| 하위 에이전트나 다른 모델에 위임 | `agent-teams:delegation` | - |

`tdd`는 새 코드를 만드는 방식이고, `test-harness`는 이미 있는 코드의 검증을 증명하는 방식이다. 같은 작업에서 순서대로 쓸 수는 있지만 동시에 실행하지 않는다.

### 5. 리뷰와 교차 검증

| 상황 | 주력 | 보조 |
|---|---|---|
| 결함 찾기 (정확성 중심) | `ai-shipping:code-review` | 기본 `/code-review` (빠른 diff 점검만 필요할 때) |
| 명세·코딩 기준 부합 여부 | `mattpocock-skills:code-review` | - |
| 문서와 실제 구현의 차이, 권한 점검 | `ai-shipping:intended-vs-implemented` | - |
| 출시 전 새로운 시각의 독립 리뷰 | `ai-shipping:independent-review` | - |
| Codex가 PR을 교차 검증 | `mattpocock-skills:code-review` (Codex) | Codex 자체 `/review` |
| PR 본문 작성 | `mattpocock-skills:pr` | - |

리뷰 Skill 세 가지(`ai-shipping:code-review`, `mattpocock-skills:code-review`, 기본 `/code-review`)는 한 번에 하나만 쓴다. 교차 검증 필수 대상은 구현하지 않은 에이전트가 PR에서 검토하는 원칙(AGENTS.md "교차 검증")이 먼저다.

### 6. 보안과 출시

| 상황 | 주력 | 보조 |
|---|---|---|
| 보안·성능·법적 감사, 첫 출시 | `ai-shipping:static-audit` | 기본 `/security-review` (브랜치 변경분만 볼 때) |
| 출시 여부 판단, 배포 관문 | `ai-shipping:release-gate` | - |
| 사용자용 릴리스 노트 | `pm-execution:release-notes` | - |

### 7. 문서와 회고

| 상황 | 주력 | 보조 |
|---|---|---|
| 시스템 문서 작성·점검 | `ai-shipping:document-app` | `ai-shipping:shipping-artifacts` (인수인계·감사용 문서 묶음) |
| 코딩 세션 회고 | `mattpocock-skills:retro` | - |
| 팀 스프린트 회고 | `pm-execution:retro` | - |
| 다른 에이전트에게 넘길 인수인계 문서 | `mattpocock-skills:handoff` | - |
| Skill 만들기와 평가 | `skill-creator:skill-creator` | `mattpocock-skills:writing-for-agents` (문서 문장 다듬기) |

`retro` 두 가지는 이름만 같고 대상이 다르다. 공통 지침(`instructions/AGENTS.md`)은 사용자 승인 없이 Skill로 고치지 않는다.

## 갱신 원칙

- 새 Skill을 설치하거나 제외하면 이 문서도 함께 고친다.
- 실제로 써 보고 주력과 보조가 바뀌면 그 이유를 `decisions.md`에 남긴다.
