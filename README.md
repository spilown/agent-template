# agent-template

여러 코딩 에이전트(Claude Code, Codex, opencode, Antigravity)가 공통으로 쓰는 전역 규칙과,
hc(herdr-core)로 워커를 띄울 때 쓰는 역할별 템플릿 세트.

이 파일은 세트를 관리하는 사람용이다. 에이전트에게 설치되지 않는다.

## 구성

| 파일 | 내용 | 설치되는 곳 |
| --- | --- | --- |
| `AGENTS.md` | 전역 규칙. 단일 출처. | 각 도구의 전역 설정 폴더 |
| `CLAUDE.md`, `GEMINI.md` | `AGENTS.md`를 가리키는 진입점 | `~/.claude/`, `~/.gemini/` |
| `hc-templates/<역할>-<도구>.md` | 워커용 hc 템플릿. `command:`에 도구 · 모델, 본문에 역할 계약 | `~/.config/herdr-core/templates/` |
| `install.sh`, `install.ps1` | 설치 스크립트 (macOS · Linux / Windows). 같은 동작이다. | — |

## 설치

```sh
bash install.sh -n personal   # 무엇이 바뀔지만 본다
bash install.sh personal      # 규칙 + personal 프로필의 템플릿
bash install.sh               # 규칙만. 템플릿은 건드리지 않는다
bash install.sh -f personal   # 내용이 다른 기존 파일도 백업 후 덮어쓴다
```

- 설정 폴더가 없는 도구는 설치되지 않은 것으로 보고 건너뛴다.
- 내용이 다른 기존 파일은 `-f` 없이는 덮어쓰지 않고 목록만 알려 준다. 전역 파일에 다른 내용이 있으면 직접 합친다.
- 이 세트의 템플릿(`description`에 `(agent-template)`)만 `-f` 없이 갱신되거나 삭제된다. 다른 hc 템플릿은 건드리지 않는다.

## 프로필

프로필은 **설치 시점에** 정한다. 그 프로필이 쓸 수 있는 도구의 템플릿만 설치되고, 나머지는 삭제된다.
한 기기에서 프로필은 한 번에 하나다. 바꾸려면 다른 프로필로 다시 설치한다.

| 프로필 | 용도 | 설치되는 도구 |
| --- | --- | --- |
| `work` | 업무 | claude, codex (회사 계정) |
| `generic` | 일반 · 공개 코드 한정 | claude, codex (회사 계정) |
| `personal` | 개인 작업 | agy |

- 대응표는 `install.sh`의 `tools_for`와 `install.ps1`의 `$toolsFor`에 있다. 고칠 때는 둘을 함께 고친다.
  템플릿의 도구는 `command:`의 첫 단어로 판별한다.
- 설치된 프로필 이름은 `~/.config/herdr-core/agent-profile`에 기록된다.

## 템플릿 고치기 · 늘리기

- **모델 바꾸기**: `hc-templates/`의 해당 파일에서 `command:` 줄을 고치고 다시 설치한다.
- **더 싼 변형 추가**: 파일을 복사해 `name`과 `command`만 바꾼다 (예: `implementer-claude-sonnet.md`).
- **역할 계약 고치기**: 같은 역할의 도구별 파일을 모두 고친다 (본문이 도구마다 복제되어 있다).
- 지킬 것:
  - `description`에 `(agent-template)`을 남긴다.
  - 대화형으로만 띄운다. `-p` 같은 일회성 출력 모드를 쓰지 않는다.
  - Codex는 반드시 `--no-daemon`. 빼면 명령이 hc 밖에서 실행된다.
  - 설치된 파일을 직접 고치지 않는다. 다음 설치 때 덮어써진다.

### opencode 템플릿 (v2.4.1 기준)

- 실행 명령은 `opencode mini --model <provider/model>`. 전체 TUI(`opencode`)에는 `--model`이 없고, `opencode run`은 일회성이라 쓰지 않는다.
- 모델 이름은 `opencode models` 출력을 그대로 쓴다.
- 프로필은 opencode가 아니라 provider가 정한다. `tools_for`에 `opencode`를 어느 프로필에 넣을지 먼저 정한다.
- `opencode mini`에는 권한 자동 승인(`--auto`)이 없다.

## 유지보수 원칙

- **모델이 자라면 규칙은 줄어든다.** 없어도 결과가 틀리지 않고 다르게 갈 뿐인 문장은 지운다.
  모델이 알 수 없는 사실과, 지능과 무관한 정책 · 게이트만 남긴다.
- **규칙을 추가할 때는 무엇을 지울지 함께 정한다.**
- **같은 실수를 두 번 교정하면 문서가 아니라 구조로 막는다** (설치 스크립트, 훅, 린트, 테스트).
  프로필을 설치 시점에 강제하는 것이 그 예다.

## 시험으로 확인된 것

2026-12-11, Windows, Antigravity CLI 1.5.27, `ask-agy` 템플릿으로 워커 하나를 띄운 결과.

- hc가 이 세트의 템플릿을 인식하고 `command:`대로 실행한다.
- **Antigravity는 처음 여는 폴더에서 신뢰 확인 창을 띄운다.** 이때 hc는 첫 지시를 보내지 않는다
  (`first_message.sent: false`). 승인한 뒤에는 템플릿 본문과 지시를 `hc send`로 직접 다시 보내야 한다.
  새 프로젝트에서는 위임 전에 그 폴더에서 `agy`를 한 번 직접 열어 신뢰해 두는 편이 낫다.
- **`agy --mode plan`은 셸 명령마다 실행 승인을 요청한다.** 승인 전까지 워커가 멈춘다
  (hc 상태 `blocked`, 종류 `permission`). 따라서 읽기 전용 `agy` 템플릿은 사람 없이 끝까지 돌지 못하고,
  `hc send` 보고도 같은 승인에 걸린다. Antigravity 설정에서 읽기 명령을 미리 허용해 두지 않으면 매번 사람이 필요하다.
- **승인이 끝나면 워커는 템플릿의 계약대로 일했다.** 한국어로 답했고, 상태(`done`) · 결과 · 근거 · 미확인 사항 형식으로
  보고했으며, `파일:라인` 인용이 실제 내용과 일치했고, 파일을 하나도 고치지 않았다.
  다만 시험한 폴더가 이 세트 자체라 프로젝트에도 `AGENTS.md`가 있었다. 규칙을 전역 파일에서 읽었는지
  프로젝트 파일에서 읽었는지는 이 시험으로 구분되지 않는다.
- 보고 주소 없이 띄웠으므로 `hc send` 보고는 확인하지 못했다. 결과는 `hc read`로 읽었다.

## 확인되지 않은 가정

- Antigravity(`agy`)가 `~/.gemini/GEMINI.md`를 전역 규칙으로 읽는지. 그래서 `agy` 템플릿 본문에 `~/.gemini/AGENTS.md`를 읽으라는 줄이 있다.
- `claude` · `codex` 템플릿과 `implementer-agy`(auto 모드)는 띄워 보지 않았다.
- macOS에서는 설치도 시험도 해 보지 않았다.
