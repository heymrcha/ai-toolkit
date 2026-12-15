# AI Product Engineering 환경 구축 및 운영 컨텍스트

## 1. 배경 및 목적

나는 Claude Code와 Codex를 활용하여 개인 웹 애플리케이션의 제품 기획, 디자인, 개발, 검증, 배포 및 개선까지 전 과정을 수행하는 AI 기반 Product Engineering 환경을 구축하려 한다.

단일 프로젝트를 개발하는 데 그치지 않고, 향후 여러 제품을 지속적으로 개발하고 운영할 수 있는 재사용 가능하고 확장 가능한 AI 개발 환경을 구축하는 것이 목적이다.

이를 위해 공통 AI 자산, 도구별 실행 환경, 개별 제품 프로젝트를 분리하여 관리한다.

## 2. 전체 시스템 아키텍처

- Local (Mac): Claude Code와 Codex의 Desktop 및 CLI 환경을 활용하여 제품 기획, 설계, 개발, 검증을 수행한다.
- AI Toolkit: 여러 프로젝트에서 재사용할 수 있는 Skills, Templates, Workflows, Scripts를 통합 관리한다.
- Claude Code & Codex: 공통 AI 자산과 제품 컨텍스트를 활용하며, 독립적인 작업 또는 상호 보완적인 협업을 수행한다.
- Product Workspace: 제품별 요구사항, 디자인, 기술 설계, 개발 규칙, 소스 코드, 테스트 및 의사결정 이력을 관리한다.
- GitHub: AI Toolkit과 개별 제품 프로젝트의 버전 관리 및 백업을 담당한다.
- Cloud: Supabase, Vercel, Cloud Agent 등을 활용하여 제품의 인프라, 배포 및 클라우드 작업 환경을 구성한다.

## 3. 디렉터리 구조

```text
~/
├── ai-toolkit/              # 개인 공통 AI 자산
│   ├── skills/
│   ├── templates/
│   ├── workflows/
│   └── scripts/
│
├── .claude/                 # Claude Code 환경
│   ├── skills/
│   ├── plugins/
│   └── settings.json
│
├── .agents/                 # Codex Skills 환경
│   └── skills/
│
├── .codex/                  # Codex 설정
│   └── config.toml
│
└── My-Product/              # 개별 제품 프로젝트
    ├── project-a/
    ├── project-b/
    └── project-c/
```

### 3.1. 각 영역의 역할

- `~/ai-toolkit/`: 특정 제품이나 AI 도구에 종속되지 않는 공통 AI 자산의 관리 공간
- `~/.claude/`: Claude Code 전용 Skills, Plugins, 설정 및 실행 환경
- `~/.agents/`: Codex에서 활용하는 Skills 환경
- `~/.codex/`: Codex 전용 설정 및 실행 환경
- `~/My-Product/`: 제품별로 독립된 컨텍스트, 문서, 설정, 소스 코드 및 Git 저장소를 관리하는 공간

## 4. AI Toolkit 구성 방향

다음 Skills 및 프레임워크를 구축하고 활용할 계획이다.

### 4.1. PM Skills

- 목적: 제품 탐색, 고객 문제 정의, 제품 전략, 요구사항 및 성장 전략
- 공식 저장소: https://github.com/phuryn/pm-skills.git

### 4.2. Product Engineering

- 목적: 제품 기획부터 구현, 검증, 출시까지의 통합 워크플로
- 공식 저장소: https://github.com/phuryn/product-engineering.git

### 4.3. Design Gym

- 목적: 디자인 탐색, 평가 및 품질 향상
- 저장소: 기존 Claude Skills 내 design-gym 폴더

### 4.4. Harness v2

- 목적: AI 에이전트의 실행 환경, 작업 절차 및 검증 체계 설계
- 공식 저장소: https://github.com/revfactory/harness.git

### 4.5. Skills for Real Engineers

- 목적: 요구사항 구체화, 기술 설계, 구현, 테스트 및 코드 품질 향상
- 공식 저장소: https://github.com/mattpocock/skills.git

### 4.6. Diagram Design

- 목적: 복잡한 개념, 시스템 아키텍처, 사용자 흐름, 데이터 모델, 프로세스 및 의사결정 구조를 명확하고 완성도 높은 다이어그램으로 시각화하는 공통 역량
- 주요 특징: HTML + SVG 기반 결과물 생성 및 브랜드 스타일 적용
- 공식 저장소: https://github.com/cathrynlavery/diagram-design.git

Diagram Design은 특정 제품 개발 단계에 한정하지 않고 제품 기획, 디자인, 기술 설계, Harness 설계, 개발 및 문서화 전반에서 필요한 경우 활용한다.

단, 지속적인 변경 및 버전 관리가 중요한 문서에서는 Mermaid 등 유지보수에 적합한 표현 방식도 고려한다.

### 4.7. 공통 구성 원칙

각 자산의 특성과 도구별 호환성을 고려하여 설치하고, 가능한 경우 공통 자산을 재사용한다.

단, 도구 전용 플러그인이나 설정은 해당 도구의 공식 설치 및 관리 방식을 따른다.

## 5. 핵심 운영 원칙

1. 재사용성 (Reusability): 공통 AI 자산은 여러 제품에서 재사용할 수 있도록 관리한다.
2. 독립성 (Independence): 공통 자산, AI 도구별 설정, 개별 제품의 컨텍스트를 분리한다.
3. 일관성 (Consistency): Claude Code와 Codex가 동일한 제품 컨텍스트, 요구사항 및 개발 원칙을 기반으로 작업하도록 한다.
4. 확장성 (Scalability): 새로운 Skills, AI 도구, 제품 프로젝트를 쉽게 추가할 수 있도록 한다.
5. 영속성 (Persistence): 중요한 제품 지식, 작업 이력 및 의사결정은 대화 세션에 의존하지 않고 파일과 Git을 통해 관리한다.
6. 협업 및 검증 (Collaboration & Verification): Claude Code와 Codex를 상호 보완적으로 활용하며, 필요시 독립적인 구현과 교차 검증을 수행한다.
7. 단순성 (Simplicity): 불필요한 중복 설치, 설정, 문서 및 과도한 워크플로를 지양한다.
8. 시각적 명확성 (Visual Clarity): 복잡한 구조와 관계는 필요한 경우 다이어그램으로 표현하여 이해와 의사결정을 돕는다. 시각화 자체가 목적이 되지 않도록 한다.

## 6. 세부 아키텍처 및 운영 정책

### 6.1. AGENTS.md와 CLAUDE.md의 관계

공통 지침은 CLAUDE.md를 단일 원본(Single Source of Truth)으로 관리하고, AGENTS.md에서 CLAUDE.md를 참조하는 방식을 의도한다.

Claude Code를 주력 에이전트로 활용하고, Codex는 독립적인 작업 및 상호 보완적인 협업과 교차 검증에 활용한다.

- CLAUDE.md: 공통 지침의 단일 원본 및 Claude Code에 필요한 지침 관리
- AGENTS.md: CLAUDE.md 참조 및 Codex 전용 지침 관리
- 공통 지침은 두 파일에 중복 작성하지 않는다.
- AGENTS.md에는 작업 시작 시 해당 범위의 CLAUDE.md를 읽고 공통 지침을 준수하도록 명시한다.

이를 통해 두 에이전트가 동일한 제품 컨텍스트와 작업 원칙을 기반으로 작업하면서도 각 도구의 고유한 기능과 독립성을 유지한다.

### 6.2. Skills 공유 방식

기본적으로 `~/ai-toolkit/skills/`를 공통 Skills의 원본 저장소로 두고, `~/.claude/skills/`와 `~/.agents/skills/`에서 심볼릭 링크(Symbolic Link)를 통해 참조하는 방식을 의도한다.

이를 통해 중복 설치를 최소화하고 Skills의 수정, 업데이트 및 버전 관리를 일원화한다.

다만 모든 Skills에 심볼릭 링크 방식을 일괄 적용하지 않는다.

다음 사항을 고려하여 적절한 설치 및 관리 방식을 선택한다.

- 도구별 호환성
- Native Plugin 지원 여부
- Hooks
- MCP
- 의존성
- 공식 설치 권장 방식

공통으로 활용할 수 있는 자산은 최대한 공유하되, 도구 전용 자산은 각 도구의 독립적인 환경에서 관리하는 것이 원칙이다.

### 6.3. Cloud Agent의 정의 및 활용 목적

Cloud Agent는 Claude Code on the web, Codex Cloud와 같이 클라우드 환경에서 작업을 수행하는 AI 코딩 에이전트를 의미한다.

기본적으로 로컬 Mac 환경을 중심으로 제품을 개발하되, 필요에 따라 클라우드 에이전트를 활용하여 다음과 같은 작업을 수행한다.

- 독립적인 기능 개발 및 병렬 작업
- 코드 리뷰 및 교차 검증
- 테스트, 버그 수정 및 리팩터링
- 장시간 실행이 필요한 비동기 작업
- 로컬 환경과 분리된 환경에서의 구현 및 검증

GitHub를 로컬 환경과 클라우드 에이전트 간의 코드 및 프로젝트 컨텍스트를 공유하는 중심으로 활용한다.

단, 로컬의 사용자 수준 설정이나 Skills가 클라우드 환경에 자동으로 공유된다고 가정하지 않는다.

클라우드 작업에 필요한 지침, Skills 및 의존성은 프로젝트 저장소 또는 별도의 초기화 설정을 통해 재현할 수 있도록 구성한다.

현재 특정 Cloud Agent에 종속된 환경을 구축하려는 것은 아니며, 향후 필요에 따라 선택적으로 활용할 수 있는 확장 가능한 구조를 지향한다.

## 7. AI 에이전트에게 요청하는 사항

앞으로 이 시스템 아키텍처와 운영 목적을 공통 컨텍스트로 이해하고, 환경 구축, Skills 설치, 프로젝트 초기화 및 제품 개발 작업에 반영해 줘.

다음 작업 원칙을 준수해 줘.

1. 작업 전 기존 디렉터리, 설치 상태 및 설정을 먼저 확인한다.
2. 기존 자산과 설정을 임의로 삭제하거나 덮어쓰지 않는다.
3. 새로운 자산을 추가할 때 공통 자산인지, 도구 전용 자산인지, 프로젝트 전용 자산인지 판단한다.
4. 공통 지침과 제품 컨텍스트는 가능한 한 단일 원본으로 관리하고, CLAUDE.md와 AGENTS.md를 통해 각 도구가 참조하도록 한다.
5. 작업의 목적과 특성에 따라 적절한 Skills를 선택적으로 활용하고, 역할이 중복되는 Skills의 불필요한 동시 실행을 지양한다.
6. 복잡한 시스템 구조, 사용자 흐름, 데이터 관계, 에이전트 워크플로 등을 설명할 때 Diagram Design의 활용을 고려한다.
7. 생성된 제품별 다이어그램은 해당 제품 프로젝트의 문서 및 설계 산출물로 관리한다.
8. 병렬 개발 시 필요한 경우 Git Worktree를 활용하여 작업 충돌을 방지한다.
9. 구조 변경이나 새로운 기술 도입이 필요한 경우 목적, 이유, 영향 범위를 먼저 설명하고 제안한다.
10. 확인되지 않거나 모호한 부분은 임의로 결정하지 말고 나에게 확인 후 진행한다.

## 8. 현재 단계 및 실행 제한

지금은 위 시스템 아키텍처와 운영 목적을 이해하는 단계다.

별도의 실행 요청이 있기 전까지 다음 작업은 수행하지 않는다.

- 파일 및 디렉터리 생성, 수정, 삭제
- Skills 및 Plugins 설치
- 심볼릭 링크 생성 및 변경
- 기존 환경 설정 변경
- Git 저장소 초기화 및 변경
- 기타 로컬 또는 클라우드 환경에 영향을 주는 작업

우선 위 내용을 충분히 이해한 후 다음 사항을 정리하여 응답해 줘.

1. 이해한 환경 구축의 목적
2. 전체 시스템 아키텍처 및 각 영역의 역할
3. Claude Code와 Codex의 관계 및 협업 방식
4. AI Toolkit의 구성 및 Skills 관리 방식
5. Local과 Cloud Agent의 연계 방식
6. 추가 확인이 필요하거나 모호한 사항
7. 설계상 잠재적인 문제 또는 개선이 필요한 사항

아직 실제 구축 작업은 시작하지 말고, 내가 다음 작업을 요청할 때까지 대기해 줘.
