# 역할별 실행 모델

> 어떤 역할의 워커를 **어떤 hc 템플릿(= 도구 · 모델)으로 띄울지** 정하는 규칙.
> 위임하는 쪽(orchestrator)만 읽는다. 워커는 읽을 필요가 없다.
> 비용 · 계정 · 개인 선호는 모델이 추론할 수 없는 사실이다. 여기 적힌 대로 따른다.

## 1. 템플릿 — 역할 × 도구마다 하나씩 미리 만들어 둔다

템플릿 이름은 `<역할>-<도구>`다. 실행 명령(도구 + 모델)은 각 템플릿 파일의 `command:` 줄에 있다 (`hc templates`로 확인).

| 역할 | claude | codex | agy |
| --- | --- | --- | --- |
| architect | `architect-claude` | `architect-codex` | `architect-agy` (읽기 전용) |
| implementer | `implementer-claude` | `implementer-codex` | `implementer-agy` |
| reviewer | `reviewer-claude` | `reviewer-codex` | `reviewer-agy` (읽기 전용) |
| ask (역할 없는 조사 · 질문) | `ask-claude` | `ask-codex` | `ask-agy` (읽기 전용) |

- 원본은 템플릿 세트의 `hc-templates/` 폴더다. `install.sh`가 `~/.config/herdr-core/templates/`로 복사한다.
- **모델을 바꾸거나 템플릿을 늘리려면 원본 폴더의 파일을 고치거나 복사해 추가하고 `bash install.sh`를 다시 실행한다.**
  설치된 파일을 직접 고치지 않는다 (다음 설치 때 덮어써진다).
- 같은 역할 · 도구에 더 싼 모델을 두고 싶으면 파일을 복사해 이름과 `command:`만 바꾼다
  (예: `implementer-claude-sonnet`). 이 표에도 한 줄 적는다.
- 템플릿을 만들거나 고칠 때 지킬 것:
  - **대화형으로만 띄운다.** `-p` 같은 일회성 출력 모드를 쓰지 않는다.
  - **Codex는 반드시 `--no-daemon`.** 빼면 명령이 hc 밖에서 실행된다.
  - `description`에 `(agent-template)`을 남긴다. 설치 스크립트가 이 표시가 있는 파일만 확인 없이 갱신한다.

## 2. 프로필 — 지금 어떤 계정으로 일하는가

| 프로필 | 용도 | 쓸 수 있는 도구 |
| --- | --- | --- |
| `work` | 업무 | claude, codex (회사 계정. 프롬프트 내용이 감사될 수 있다.) |
| `personal` | 개인 작업 | agy만 |
| `generic` | 일반 · 공개 코드에 한해서 | claude, codex (회사 계정) |

**활성 프로필은 아래 순서로 정한다. 기본값은 없다.**

1. 프로젝트의 `.agents/profile` 파일 (내용은 프로필 이름 한 단어)
2. 환경변수 `AGENT_PROFILE`
3. 둘 다 없으면 **사용자에게 묻는다.** 추측하지 않는다.

## 3. 역할 × 프로필 → 기본 템플릿

| 역할 | work | personal | generic |
| --- | --- | --- | --- |
| architect | `architect-codex` | `architect-agy` | — |
| implementer | `implementer-claude` | `implementer-agy` | `implementer-claude` |
| reviewer | `reviewer-codex` | `reviewer-agy` | `reviewer-codex` |
| ask | `ask-codex` | `ask-agy` | — |

- `—` = 그 프로필에서는 이 역할을 위임하지 않는다.
- orchestrator는 표에 없다. 사용자가 직접 시작한 세션이 orchestrator이며, 그 모델은 사용자가 고른 것이다.

## 4. 게이트

- **기본은 3절의 템플릿이다.** 같은 프로필이 쓸 수 있는 도구의 다른 템플릿(예: `work`에서 `reviewer-claude`)은
  사용자가 지시했거나 승인했을 때만 쓴다. 더 낫다고 판단되면 제안만 한다.
- **프로필이 쓸 수 없는 도구의 템플릿은 어떤 경우에도 띄우지 않는다.** 칸이 `—`이면 임의 대체하지 않고
  사용자에게 알려 프로필 전환을 제안한다.
- **회사 계정 도구(claude, codex)에 개인 · 고객 · 기밀 맥락을 넘기지 않는다.**
  감사는 템플릿 이름이 아니라 프롬프트 내용 기준이다. 지시서도 프롬프트다.
- 이 세트의 템플릿(`description`에 `(agent-template)`)이 아닌 hc 템플릿으로는 워커를 띄우지 않는다.
- 실제로 띄운 템플릿과 프로필을 지시서의 `Template`에 기록한다.

## 5. 프로젝트별 예외

프로젝트에 `.agents/models.md`가 있으면 그 표가 이 표보다 우선한다. 없는 칸은 이 표를 따른다.

## 6. opencode를 템플릿으로 쓸 때

opencode는 다른 도구와 모델 지정 방식이 다르다 (v2.4.1 기준, `opencode <subcommand> --help`로 확인).

| 실행 형태 | 대화형 | 모델 지정 | 템플릿으로 |
| --- | --- | --- | --- |
| `opencode` (전체 TUI) | 예 | `--model` 없음. `~/.config/opencode/opencode.json`의 `"model"`을 따른다 | 가능하지만 모델을 템플릿별로 못 바꾼다 |
| `opencode mini` | 예 | `--model <provider/model>` | **이것을 쓴다** |
| `opencode run` | 아니오 (일회성) | `--model <provider/model>` | 쓰지 않는다 (1절의 대화형 규칙) |

- **템플릿의 실행 명령**: `command: opencode mini --model <provider/model>`. 기존 템플릿 파일을 복사해 만든다.
- **모델 이름**은 `opencode models`가 출력하는 `provider/model` 그대로 쓴다. 추측해서 적지 않는다.
- **프로필은 opencode가 아니라 provider가 정한다.** 같은 opencode라도 어떤 provider를 거치느냐에 따라
  회사 계정일 수도, 개인 · 로컬 모델일 수도 있다. 2절 · 3절 표에 넣기 전에 그 provider가 어느 프로필에 속하는지 사용자에게 확인한다.
- **지시를 실행 인자로 붙이지 않는다.** `opencode`의 위치 인자는 프롬프트가 아니라 시작 디렉터리다.
  템플릿으로 띄우면 hc가 첫 지시를 메시지로 보내므로 문제없다. 직접 띄울 때는 `--prompt`를 쓴다.
- **권한 자동 승인(`--auto`)은 `opencode mini`에 없다.** 권한 요청이 뜨면 워커가 멈추므로
  orchestrator가 화면을 읽고 사용자에게 올린다 (`hc --skill`의 blocked 처리).
- **opencode가 orchestrator일 때** 그 모델은 `opencode.json`의 `"model"`이다. 이 표와 무관하다.
