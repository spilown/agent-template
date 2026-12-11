# Task: <task-id> — <한 줄 제목>

> 작업 하나의 지시와 결과. 규칙은 `AGENTS.md` 5절.
> 복사해서 프로젝트의 `.agents/handoff/<task-id>.md`로 저장한다.

## 지시 (orchestrator 작성 · 워커는 수정 금지)

- **Role**: <architect | implementer | reviewer>
- **Playbook**: <investigation | bug-fix | session-pickup | none>
- **Template**: <hc 템플릿 이름> / 프로필 <work | personal | generic> (기본과 다르면 이유)
- **보고 대상**: `hc send <orchestrator의 터미널 ID>`
- **Goal**: (한 줄)
- **수정 범위**: (고쳐도 되는 파일·디렉터리. 그 밖은 읽기 전용)
- **완료 조건**: (검증 가능한 형태로)
- **컨텍스트**: (읽어야 할 파일, 이미 확정된 결정, 선행 작업의 지시서 경로)

## 결과 (워커 작성 · 읽기 전용 템플릿이면 `hc send`로 보고하고 orchestrator가 옮겨 적음)

- **Status**: <done | blocked | failed>
- **한 일**:
- **증거**: (실행한 명령과 출력, 커밋 SHA)
- **변경 파일**:
- **미해결 / 질문**: (`blocked`면 필수 — 무엇을 누가 결정해야 하는지)
