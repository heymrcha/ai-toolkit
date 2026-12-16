# ai-toolkit

Claude Code와 Codex로 여러 웹 제품을 기획부터 배포까지 만들고 운영하기 위한 개인 공통 AI 자산 저장소다. 특정 제품이나 도구에 묶이지 않는 지침, 제품 템플릿, 스크립트, 외부 자산 목록을 한곳에서 관리한다.

## 구성 원칙

- **공통, 도구 전용, 제품 전용을 분리한다.** 공통 자산은 이 저장소에, 도구 설정은 `~/.claude/`·`~/.codex/`에, 제품 컨텍스트는 각 제품 저장소에 둔다.
- **공통 지침의 원본은 하나다.** `instructions/AGENTS.md`를 Claude Code는 `@` import로, Codex는 symlink로 읽는다.
- **Claude Code는 주력 구현, Codex는 독립 작업·보완·교차 검증을 맡는다.** 고위험 변경은 병합 전 PR에서 구현하지 않은 에이전트가 검증한다.
- **외부 자산은 공식 설치 방식을 우선하고 버전을 고정한다.** 설치 출처, Commit SHA, 업데이트 등급은 `sources.yaml`에 기록한다.
- **결정은 대화가 아니라 파일과 Git에 남긴다.** `docs/decisions.md`

## 디렉터리

| 경로 | 내용 |
|---|---|
| `instructions/AGENTS.md` | Claude Code와 Codex 공통 전역 지침 (단일 원본) |
| `instructions/claude-global.md` | `~/.claude/CLAUDE.md`가 가리키는 파일. 공통 지침 import와 Claude 전용 지침 |
| `templates/product/` | 새 제품 저장소 템플릿 (AGENTS.md, CLAUDE.md, PR 템플릿, docs 구성, .gitignore) |
| `scripts/` | 제품 생성, 핵심 지침 동기화, 외부 자산 업데이트 점검 |
| `sources.yaml` | 설치한 외부 Plugin·Skills의 출처, 버전, SHA, 업데이트 등급 |
| `docs/product-setup.md` | 제품 저장소 시작, 교차 검증, 클라우드 세션 절차 |
| `docs/skills-roles.md` | 역할이 겹치는 Skills의 주력과 보조, 도구별 사용 가능 범위 |
| `docs/decisions.md` | 구축과 운영 중 확정한 결정 기록 |
| `docs/context/` | 처음 설계 입력 문서 |
| `external/`, `local/` | 외부 원본 clone과 재배포할 수 없는 로컬 자산 (Git 제외) |

## 연결 구조

```text
~/.claude/CLAUDE.md  ──symlink──▶ instructions/claude-global.md ──@import──▶ instructions/AGENTS.md
~/.codex/AGENTS.md   ──symlink──▶ instructions/AGENTS.md

instructions/AGENTS.md의 core 영역 ──sync-core.sh──▶ 각 제품 저장소 AGENTS.md
```

클라우드 에이전트(Claude Code on the web, Codex Cloud)는 로컬 전역 지침을 읽지 못한다. 그래서 핵심 영역(커뮤니케이션, 교차 검증, 보안)을 제품 저장소에 동기화해 클라우드에서도 같은 원칙이 적용되게 한다.

## 사용법

```bash
# 새 제품 저장소 만들기 (~/My-Product/<제품명>/)
scripts/new-product.sh <제품명>

# 공통 지침의 핵심 영역을 제품 저장소에 동기화 / 차이만 확인
scripts/sync-core.sh <제품 경로>
scripts/sync-core.sh <제품 경로> --check

# 고정한 외부 자산의 업데이트 점검 (읽기 전용)
scripts/check-updates.sh
scripts/check-updates.sh tier2-pinned
```

`new-product.sh`는 GitHub 원격 생성, push, 의존성·Plugin 설치를 하지 않는다. 이후 절차는 `docs/product-setup.md`를 따른다.

## 공통 AI 자산

| 자산 | 용도 | Claude Code | Codex |
|---|---|---|---|
| PM Skills | 제품 탐색, 전략, 요구사항, 성장 | O | O |
| Product Engineering | 기획부터 구현, 검증, 출시까지 | O | X |
| Design Gym | 디자인 평가와 감각 훈련 | O | O |
| Harness | 제품 전용 에이전트·Skill 구성 | O | X |
| Skills for Real Engineers | 명세, 설계, TDD, 코드 품질 | O | O |
| Diagram Design | 구조와 흐름 시각화 | O | O |

버전과 설치 명령은 `sources.yaml`, 상황별 선택 기준은 `docs/skills-roles.md`를 본다.

## 업데이트 등급

| 등급 | 대상 | 방식 |
|---|---|---|
| tier1-auto | 공식 marketplace | 도구가 자동 업데이트 |
| tier2-pinned | Hook·MCP·스크립트를 실행하는 외부 Plugin | SHA 고정, 검토 후 수동 업데이트 |
| tier3-batch | 문서형 Skills | SHA 고정, 월 1회 일괄 점검 |
| local | 직접 관리하는 로컬 자산 | 해당 없음 |

## 보안

- 이 저장소는 public이다. 비밀정보, 인증정보, 개인정보, 제품의 비공개 정보는 커밋하지 않는다.
- 커밋 이메일은 GitHub noreply 주소를 쓰고, 커밋과 push 전에 gitleaks로 검사한다.
- 지침만으로 보안이 강제된다고 가정하지 않는다. 민감 파일 읽기 차단, Codex 작업 폴더 신뢰 범위, 제품별 샌드박스 설정을 함께 쓴다.
