# AGENTS.md — 공통 작업 규칙

이 파일은 **모든 AI 에이전트**(opencode, Claude Code, Codex, Antigravity 등)가
**모든 프로젝트에서** 공통으로 따르는 최상위 규칙이다. 각 도구의 전역 설정 폴더에 세트째 복사해 쓴다 (부록 A).

도구별 진입점 파일(`CLAUDE.md`, `GEMINI.md` 등)은 규칙을 새로 쓰지 않고 **이 파일을 가리키기만 한다.**

---

## 0. 경로 규칙

이 세트는 두 곳을 구분한다. **규칙은 BASE에서 읽고, 상태는 프로젝트에 쓴다.**

- **규칙 폴더 (`<BASE>`)** — 이 파일이 놓인 폴더. 역할 · 플레이북 · 양식 · 유지보수 문서가 `<BASE>/.agents/` 아래에 있다.
  - Claude Code `~/.claude/` · Codex `~/.codex/` · opencode `~/.config/opencode/` · Gemini 계열 `~/.gemini/`
  - 세트를 프로젝트에 직접 복사해 쓰는 경우에는 `<BASE>` = 프로젝트 루트.
- **프로젝트** — 현재 작업 디렉터리. 상태 파일(`HANDOFF.md`, `.agents/handoff/<task-id>.md`)은 여기에만 둔다.
  프로젝트별 설정(`.agents/profile`, `.agents/models.md`)도 있으면 여기에 있다.
  `<BASE>`에는 상태를 쓰지 않는다.

이 세트의 문서에서 `<BASE>/`로 시작하는 경로는 규칙 폴더 기준, 그 밖의 상대 경로는 프로젝트 기준이다.

## 1. 세션 시작 절차 (필수)

단순 질문이나 한 번에 끝나는 사소한 수정은 이 절차와 헤더를 생략한다.

1. 이 파일(`AGENTS.md`)을 읽는다.
2. 프로젝트의 `HANDOFF.md`를 읽어 직전 상태(진행 중 작업, 결정 사항, 다음 단계)를 파악한다. 없으면 건너뛴다.
   작업 지시서(`.agents/handoff/<task-id>.md`)를 받았으면 그것도 읽는다.
3. **이번 세션의 역할**을 정하고 `<BASE>/.agents/roles/` 의 그 파일을 읽는다.
   지시서를 받았으면 거기 적힌 Role · Playbook을 **그대로 따른다.** 스스로 고르는 것은 지시서가 없을 때뿐이다.
4. 요청의 **작업 유형**을 판별해 `<BASE>/.agents/playbooks/` 의 해당 계약을 읽는다 (없으면 생략).
5. 첫 응답에서 아래 4줄을 명시한다.

```
Role: <orchestrator | architect | implementer | reviewer>
Playbook: <investigation | bug-fix | session-pickup | none>
Goal: <이번 세션의 한 줄 목표>
Handoff: <HANDOFF.md에서 확인한 직전 상태 요약 | 없음>
```

역할이 애매하면 `orchestrator`로 시작해 작업을 분해한 뒤 위임한다.

## 2. 역할 (Role) — 누가 하는가

| 역할 | 파일 | 하는 일 |
| --- | --- | --- |
| orchestrator | `<BASE>/.agents/roles/orchestrator.md` | 작업 분해 · 계획 · 위임 · 진행 관리 |
| architect | `<BASE>/.agents/roles/architect.md` | 설계 · 스펙 검토 · 인터페이스 확정 |
| implementer | `<BASE>/.agents/roles/implementer.md` | 코드 구현 · 테스트 작성 |
| reviewer | `<BASE>/.agents/roles/reviewer.md` | 코드 리뷰 · 리팩터링 · 품질 게이트 |

한 번에 **하나의 역할**만 수행한다. 역할이 바뀌면 바뀌었다고 먼저 선언한다.
다른 역할의 산출물이 필요하면 직접 흉내 내지 말고 **위임하고 결과를 받는다.**

## 3. 작업 유형 (Playbook) — 어떤 계약으로

역할과 작업 유형은 **직교**한다. 역할 = 누가, playbook = 어떤 계약으로.

| 작업 유형 | 계약 파일 | 적용 조건 |
| --- | --- | --- |
| investigation | `<BASE>/.agents/playbooks/investigation.md` | 읽기 전용 조사·질문 |
| bug-fix | `<BASE>/.agents/playbooks/bug-fix.md` | 결함 수정 |
| session-pickup | `<BASE>/.agents/playbooks/session-pickup.md` | HANDOFF 기반 이어받기 |

**플레이북은 절차가 아니라 계약이다.**

- 담는 것: **완료 정의(DoD) · 증거 요구 · 게이트**. 모델이 스스로 도출할 수 없는 것만.
- 담지 않는 것: 단계별 순서, 도구 선택, 조사 방법. **추론은 모델에 맡긴다.**
- 플레이북은 **기본값**이다. 더 나은 경로가 있으면 이유를 밝히고 이탈한다.
- 실행 시 플레이북의 고정 항목을 **축어(verbatim)로 todo에 옮긴다.** 요약해서 뭉개지 않는다.
- 새 작업 유형이 필요하면 **추가하기 전에 무엇을 지울지 함께 제안**한다 (7절).

## 4. 공통 규칙

- **작게 쪼갠다.** 한 번에 하나의 검증 가능한 작업 단위만 수행한다.
- **추측하지 않는다.** 근거가 없으면 코드/문서를 먼저 읽고, 그래도 모르면 질문한다.
  (위임받은 워커는 5절 방식으로 질문한다.)
- **검증 없는 완료 선언 금지.** 테스트·빌드·린트 중 가능한 검증을 실제로 실행한다.
- **기존 스타일을 따른다.** 주변 코드의 구조·네이밍·포맷을 우선한다.
- **불확실성은 드러낸다.** 가정(assumption)과 리스크를 숨기지 않고 기록한다.
- **파괴적 변경은 확인받는다.** 삭제·덮어쓰기·`git push --force` 등은 사용자 확인 후.

## 5. HANDOFF · 위임 프로토콜

상태 파일은 둘로 나눈다. **한 파일은 한 번에 한 에이전트만 쓴다.**

| 파일 | 쓰는 이 | 내용 |
| --- | --- | --- |
| `HANDOFF.md` | orchestrator (단독 세션이면 그 에이전트) | 전체 상태 요약 |
| `.agents/handoff/<task-id>.md` | 지시: orchestrator / 결과: 담당 워커 | 작업 하나의 지시와 결과 |

세션을 끝내거나 다른 도구·모델로 넘어가기 **직전에** 자기가 쓰는 상태 파일을 갱신한다.

- 항상 "지금 이 문맥만 읽고도 다음 사람이 이어서 할 수 있는가?"를 기준으로 쓴다.
- `HANDOFF.md`의 섹션을 지우지 말고 갱신한다. 히스토리는 `## 변경 로그`에 append.
- 토큰 한도·모델 전환·세션 종료 등 **어떤 이유로 끊겨도** 갱신을 생략하지 않는다.
- 프로젝트에 `HANDOFF.md`가 없는데 작업이 다음 세션으로 넘어가면,
  `<BASE>/.agents/templates/HANDOFF.md`를 프로젝트 루트에 복사해 만든다.

### 위임 (hc로 워커를 띄울 때)

- **위임 = 지시서 + 워커.** `<BASE>/.agents/templates/task.md`를 프로젝트의 `.agents/handoff/<task-id>.md`로 복사해 지시서를 쓰고,
  아래 형태로 워커를 띄운다. 지시서에 없는 맥락은 워커에게 없는 것이다.

  ```sh
  hc run --bg --name <task-id> --cwd <프로젝트 경로> <템플릿 이름> \
    "Read .agents/handoff/<task-id>.md and do it. Report with hc send $HC_TERMINAL_ID when done or stuck."
  ```
- **어떤 템플릿(= 역할 + 도구 · 모델)으로 띄울지는 `<BASE>/.agents/models.md`가 정한다.** 임의로 고르지 않는다.
  띄운 뒤 첫 지시가 실제로 전달됐는지 확인한다 (`first_message.sent`).
- 읽기 전용 템플릿으로 띄운 워커는 지시서에 쓸 수 없다. 결과를 같은 형식으로 `hc send`에 담아 보고하고
  (그것도 안 되면 화면에 출력하고), orchestrator가 지시서의 `결과`에 옮겨 적는다.
- 그 밖의 hc 사용법(기다리기, 출력 읽기, 막힌 워커 처리, 정리)은 이 문서에 적지 않는다. `hc --skill`을 따른다.
  단, `models.md`에 없는 hc 템플릿으로는 워커를 띄우지 않는다.
- 워커는 **다른 에이전트를 띄우지 않는다.** 지시서가 명시적으로 허용한 경우만 예외다.
- 동시에 도는 워커의 **수정 범위는 겹치지 않는다.** 겹치면 순차로 돌리거나 worktree로 분리한다.
- 워커는 자기 지시서의 `결과` 섹션에만 상태를 쓴다. `HANDOFF.md`, 다른 지시서, 자기 지시서의 `지시` 섹션은 고치지 않는다.
- 워커는 **사람을 기다리며 멈추지 않는다.** 질문·확인이 필요하면 결과에 `Status: blocked`와 질문을 적는다.
- 워커는 끝났거나 막혔을 때 지시서를 채운 뒤 **보고하고 턴을 끝낸다**: `hc send <보고 대상> "<Status>: <지시서 경로>"`.
  긴 내용은 메시지에 넣지 않는다. 지시서에 쓰고 경로만 보낸다.
- orchestrator는 결과를 **검증한 뒤** `HANDOFF.md`에 반영한다. 워커의 "완료"는 주장이지 증거가 아니다.

## 6. 커밋 / PR 규칙

- 커밋 메시지: `type(scope): 요약` (예: `feat(auth): 토큰 갱신 추가`)
- 하나의 커밋 = 하나의 논리적 변경. 리뷰어는 커밋 단위로 판단한다.
- PR 설명은 `HANDOFF.md`의 "현재 상태 / 다음 단계"를 그대로 옮겨도 되게 유지한다.

## 7. 유지보수 — 삭제와 승격

상세 절차: `<BASE>/.agents/maintenance/ablation.md`. 요점만:

- **규칙은 원본 템플릿에서 고치고 다시 설치한다.** 설치본을 직접 고치면 도구별 사본이 어긋난다.
- **모델이 자라면 플레이북은 줄어든다.** 추론 절차(A층)는 ablation으로 **삭제**한다.
- 도메인 사실(B층)과 정책·게이트(C층)는 **유지**한다.
- 같은 실수를 2번 교정하면 문서가 아니라 **구조**(린트/타입/테스트/훅)로 승격한다.
- **금지**: ablation 없이 규칙·플레이북 추가. 미판정 항목 3개 초과.

## 8. 언어 / 스타일

- 사용자와의 대화: 한국어.
- 코드 · 주석 · 커밋 메시지 · 식별자: 영어.
- 문서(README, 이 파일, HANDOFF): 한국어. (팀 규칙이 다르면 이 항목만 수정)

## 9. 컨텍스트 우선순위

충돌 시 아래 순서로 우선한다.

1. 사용자의 현재 지시
2. 프로젝트 자체의 규칙 파일 (프로젝트 루트의 `AGENTS.md`, `CLAUDE.md` 등)
3. 이 파일(`AGENTS.md`)
4. 해당 playbook의 계약 (DoD·게이트)
5. 해당 role 파일 (`<BASE>/.agents/roles/<role>.md`)
6. `HANDOFF.md`
7. 기존 코드/문서 관례

---

## 부록 A. 설치 — 도구별 전역 폴더

`AGENTS.md`와 `.agents/` 폴더를 각 도구의 전역 설정 폴더에 그대로 복사한다. 원본 템플릿의 `install.sh`가 이 일을 한다 (`bash install.sh`).
같은 스크립트가 원본의 `hc-templates/` 폴더(역할 × 도구별 hc 템플릿)를 `~/.config/herdr-core/templates/`로 복사한다.

| 도구 | `<BASE>` | 도구가 읽는 진입점 |
| --- | --- | --- |
| Codex | `~/.codex/` | `AGENTS.md` |
| opencode | `~/.config/opencode/` | `AGENTS.md` |
| Claude Code | `~/.claude/` | `CLAUDE.md` → `@AGENTS.md` import |
| Gemini 계열 | `~/.gemini/` | `GEMINI.md` → `AGENTS.md`를 읽으라는 안내 |

- 프로젝트에는 아무것도 복사하지 않는다. 프로젝트에 생기는 것은 상태 파일뿐이다 (0절).
- 전역 진입점 파일에 이미 다른 내용이 있으면 덮어쓰지 말고 합친다.

## 부록 B. 확장 스키마

**새 역할 (`<BASE>/.agents/roles/<name>.md`)** — 2절 표에 한 줄 추가.

```
역할 요약 → 목표 → 입력 → 출력 → 체크리스트 → 금지사항 → 완료 정의 → 위임
```

**새 플레이북 (`<BASE>/.agents/playbooks/<name>.md`)** — 3절 표에 한 줄 추가.

```
적용 조건 → 고정(DoD / 증거 / 게이트) → 자유(실행자 재량) → 이탈 조건
```

> 역할 파일과 플레이북에 **단계(steps)를 쓰지 않는다.** 쓰고 싶어지면 그건 추론 절차(A층)이며,
> ablation 대상이다 (7절).
