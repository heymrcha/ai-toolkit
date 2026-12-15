# {{PRODUCT_NAME}} 작업 지침

Claude Code와 Codex가 함께 따르는 이 제품의 지침이다. 이 파일이 제품 지침의 원본이며, CLAUDE.md는 이 파일을 불러온다.

<!-- core:begin (ai-toolkit에서 동기화되는 영역. 직접 수정하지 않는다. 원본: ai-toolkit/instructions/AGENTS.md, 갱신: ai-toolkit/scripts/sync-core.sh) -->
<!-- core:end -->

## 제품 개요

- 목적: (이 제품이 해결하는 문제)
- 사용자: (주요 사용자)
- 저장소 공개 범위: (public 또는 private)

## 기술 스택과 명령

- 스택: (언어, 프레임워크, DB, 배포 환경)
- 패키지 관리자: (npm, pnpm 등)

| 목적 | 명령 |
|---|---|
| 의존성 설치 | (예: `pnpm install`) |
| 개발 서버 | (예: `pnpm dev`) |
| 테스트 | (예: `pnpm test`) |
| 린트·타입 검사 | (예: `pnpm lint && pnpm typecheck`) |
| 빌드 | (예: `pnpm build`) |

- 변경을 마치면 테스트와 린트·타입 검사를 실행하고 결과를 보고한다.

## 디렉터리 구조

```
(주요 디렉터리와 역할)
```

## 핵심 비즈니스 로직

교차 검증이 필수인 이 제품의 핵심 기능과 경로다. 아래 경로를 바꾸는 변경은 공통 지침의 교차 검증 절차를 따른다.

| 기능 | 경로 |
|---|---|
| (예: 주문 생성과 금액 계산) | (예: `src/orders/**`) |

## 코딩 규칙

- (제품에 적용할 규칙. 공통 지침과 겹치는 내용은 적지 않는다)

## 문서

- 시스템 문서와 안내: `docs/`
- 결정 기록(ADR): `docs/adr/`
- 다이어그램: `docs/diagrams/`
- 대시보드에서 바꾼 설정(Supabase, Vercel 등)은 `docs/`나 migration으로 남긴다.

## Skill 산출물

- Claude Code와 Codex가 함께 쓰는 Skill의 설정(예: `setup-matt-pocock-skills`의 `## Agent skills`)은 이 파일에 쓴다. CLAUDE.md에 쓰지 않는다.
- Claude Code 전용 Skill(예: Harness)의 기록은 CLAUDE.md의 "Claude 전용" 영역에 둔다.
