# Claude Code

## 참고 자료

- [Quickstart](https://code.claude.com/docs/en/quickstart)
- [Claude Code 작동 방식](https://code.claude.com/docs/ko/how-claude-code-works)
- [Cheatsheet](https://support.claude.com/en/articles/14553413-claude-code-cheatsheet)
- [샌드박스](https://code.claude.com/docs/ko/sandboxing)
- [CLAUDE.md 사용법](https://claude.com/ko/resources/articles/using-claude-md-files)
- [Agentic coding 소개](https://claude.com/ko/resources/articles/introduction-to-agentic-coding)

## 지침과 설정

Claude는 이전 대화를 모르는 상태로 세션을 시작하므로 세션이 바뀌어도 유지할 내용은 [`CLAUDE.md`와 `MEMORY.md`](https://code.claude.com/docs/en/memory)에 저장함. Claude Code의 동작은 [`settings.json`](https://code.claude.com/docs/en/settings)으로 설정함.

| 구분 | 내용 | 작성자 | 적용 방식 |
| --- | --- | --- | --- |
| `CLAUDE.md` | Claude가 따를 지침 | 사용자 | 세션을 시작할 때 Claude가 읽음 |
| `MEMORY.md` | Claude가 작업하며 저장한 memory의 목차 | Claude | 세션을 시작할 때 Claude가 앞부분 (200줄 또는 25KB)만 읽고 목차가 가리키는 파일은 필요할 때 읽음 |
| `settings.json` | 권한, 샌드박스, 모델 등의 설정 | 사용자, Claude Code | Claude Code가 강제로 적용함 |

각 파일의 위치는 다음과 같음.

```
~/.claude/                            # 전역: 모든 프로젝트에 적용
├── CLAUDE.md                         # 지침
├── settings.json                     # 설정
└── projects/<project>/               # Claude Code가 프로젝트별로 저장
    ├── <session-id>.jsonl            # 세션 (대화 기록)
    └── memory/
        ├── MEMORY.md                 # memory의 목차
        └── <topic>.md                # memory 하나당 파일 하나

<project>/                            # 프로젝트: 이 프로젝트에만 적용
├── CLAUDE.md                         # 지침 (.claude/CLAUDE.md도 가능)
├── CLAUDE.local.md                   # 개인용 지침 (Git에 올리지 않음)
└── .claude/
    ├── settings.json                 # 설정
    └── settings.local.json           # 개인용 설정 (Git에 올리지 않음)
```

- **지침과 강제의 차이**: `CLAUDE.md`와 `MEMORY.md`는 Claude가 참고하는 글이라서 Claude가 지키지 않을 수 있음. 반드시 막아야 하는 동작은 `settings.json`의 권한 규칙으로 설정함.
- **범위가 겹칠 때**: `CLAUDE.md`는 전역과 프로젝트 내용을 Claude가 모두 읽음. `settings.json`은 같은 항목이면 프로젝트 개인용, 프로젝트, 전역 순으로 우선하고 권한 규칙 같은 목록은 대부분 합쳐짐.
- **전역 개인용 파일**: `~/.claude/`의 `CLAUDE.local.md`와 `settings.local.json`은 프로젝트의 개인용 파일과 달리 자동으로 적용되지 않으므로 따로 명시해야 함.
  - `CLAUDE.local.md`: `~/.claude/CLAUDE.md`에 `@~/.claude/CLAUDE.local.md`를 적어야 함.
  - `settings.local.json`: `claude --settings ~/.claude/settings.local.json`으로 실행해야 함.
- **세션이 삭제될 때**: Claude Code는 30일이 지난 세션을 삭제하지만 `MEMORY.md`와 memory 파일은 삭제하지 않음. 세션 보관 기간은 `settings.json`의 `cleanupPeriodDays`로 바꿀 수 있음.
- **`settings.json`으로 memory 기능 끄기**: `autoMemoryEnabled`를 `false`로 설정하면 Claude가 `MEMORY.md`를 사용하지 않음.

파일을 관리할 때 참고할 점:

- `CLAUDE.md` 같은 Markdown 파일은 제목과 리스트의 레벨 등 구조도 Claude가 의미를 파악하는 데 영향을 줌. 하위 항목은 상위 항목에 딸린 내용으로 읽힐 수 있으므로 관련 있는 내용끼리 묶고 레벨을 맞춰야 함.
- `CLAUDE.md`에 사용자 참고용 메모를 남기려면 `<!-- -->` 주석을 사용함. Claude Code가 세션을 시작할 때 주석을 빼고 Claude에게 전달함.
- `/doctor`: `CLAUDE.md`와 `settings.json`을 점검함.
- `settings.json` 포맷팅: 공식 기능이 없으므로 `/config`에서 아무 값이나 바꿨다가 되돌리는 편법을 사용함.
- `.claude/.cc-writes/`: 샌드박스가 작업 폴더의 `.claude` 폴더 접근을 제한하기 위해 강제로 만드는 빈 폴더. 작업이 끝나도 자동으로 삭제되지 않으므로 스크립트로 지우거나 무시하면 됨.

`/init`으로 `CLAUDE.md`를 생성하기 전에 확인할 것:

- `.gitignore`에 적힌 파일은 컨텍스트에 자동으로 들어가지 않으므로 따로 제거할 필요 없음.
- `.gitignore`에 없는 파일은 Git이 추적하지 않아도 컨텍스트에 들어갈 수 있으므로 주의. 사용하지 않는 코드, binary blob, 민감한 데이터가 담긴 파일 (`.env` 등)이 있다면 반드시 제거하거나 `.gitignore`에 추가.

환경 설정:

- `DISABLE_TELEMETRY`: telemetry뿐 아니라 Anthropic에서 기능 플래그를 받아 오는 것도 막아 계정 설정이 기기 간에 공유되지 않음.
- Claude에는 시스템 프롬프트와 동일한 기능이 없음. [설정] - [내 Claude]에서 모든 채팅에 적용되는 제한만 설정할 수 있음.
- `autoUpdatesChannel`: 업데이트 채널 선택

| 구분 | `stable` | `latest` |
| --- | --- | --- |
| 배포 시점 | 약 1주 검증 후 (태그 갱신 시점의 history는 없음) | 출시 즉시 (보통 출시와 동시에 태그 갱신) |
| 안정성 | 큰 회귀 (regression)가 있는 버전은 건너뜀 | 검증 기간 없음 |
| 버그 수정 | hotfix가 패치되지 않으므로 주의 | 수정 버전이 바로 반영됨 |
| 동작 예측 | 변경이 적고 느리게 들어와서 예측하기 쉬움 | 변경이 잦음 |

## 접근 제어

현재 프로젝트에서 외부 접근을 제어하려면 `.claude/settings.local.json`에 접근 권한을 추가함.

- `deny`가 `allow`보다 항상 우선함. "~를 제외하고"처럼 예외를 지정하는 문법은 없음.
- `Read` deny 규칙은 같은 경로의 `Edit`, `Write` 도구도 막음. 새 파일을 만드는 것도 막음.
- `settings.json`의 권한 규칙은 Claude Code의 접근만 제어함. Claude Code가 실행한 Bash 명령어나 Python 스크립트 등으로 우회해서 접근하는 것까지는 막지 못함.
  - 우회 접근까지 막으려면 컨테이너나 샌드박스처럼 OS 수준에서 프로세스를 격리하는 기능이 필요함.
  - 샌드박스를 켜면 `permissions`에 설정한 파일 접근 규칙이 Bash 명령어와 그 하위 프로세스에도 적용됨. Claude Code 전체를 격리하려면 컨테이너 안에서 실행해야 함.

`Read`, `Edit` 권한 규칙은 경로의 접두사에 따라 기준 위치가 달라짐.

- `//path`: 파일시스템 루트 (절대 경로)
- `~/path`: 홈 디렉터리
- `/path`: 규칙이 적힌 설정 파일 쪽. 절대 경로가 아니므로 주의.
  - 프로젝트 설정 (`<project>/.claude/settings.json`)에 적으면 `<project>`가 기준임. 예를 들어 `Read(/.github/workflows/**)`를 `deny`에 추가하면 Claude가 `<project>/.github/workflows`의 CI 설정에 접근하지 못함.
- `./path` 또는 `path`: 현재 작업 디렉터리

> [!WARNING]
> **Linux 샌드박스 (WSL2 포함)에서는 경로 중간의 `**`가 일부 규칙에서 동작하지 않음**.
>
> - `Read` deny 규칙: `//**/.env`처럼 `//` 바로 다음에 오면 동작하지 않음. `~/**/.env`, `/**/.env`, `./**/.env`처럼 나머지 접두사에서는 잘 동작함.
> - `Edit` 규칙: 접두사와 관계없이 동작하지 않음. `~/build/**`처럼 끝에 오는 `/**`만 동작함.

Git 저장소에서는 파일 접근만 차단하면 파일 내용이 읽히는 것을 완전히 막을 수 없음. 커밋된 적이 있는 파일은 내용이 `.git`에도 저장되어 있기 때문임.

- `Read` deny 규칙으로 막은 파일도 `git show HEAD:<file>`이나 `git log -p`로 내용을 읽을 수 있음. 원본 파일이 아니라 `.git`에서 읽으므로 샌드박스에서도 막히지 않음.
- Claude가 로그와 커밋을 읽을 수 있으므로 삭제한 파일이나 `.gitignore`에 추가한 파일도 **이전 커밋에 남아 있는 내용이 읽힐 수 있음**.

Git 히스토리를 Claude가 읽지 못하게 하려면 프로젝트 설정의 `permissions.deny`에 `Read(/.git/**)`를 추가해 `.git` 폴더를 차단하고 `git log`가 실패하는지 확인함.

git 명령어만 차단하는 방법과의 차이는 다음과 같음.

| 구분 | `.git` 폴더 읽기 차단 | git 명령어 차단 |
| --- | --- | --- |
| git 명령어 사용 | 사실상 불가 | 차단한 명령어만 불가 |
| `permissions.deny` 설정 예시 | `Read(/.git/**)` | `Bash(git *)` 또는 `Bash(git log *)` |
| 히스토리 노출 | 샌드박스가 제대로 적용되는 동안 막힘 | 등록한 명령어는 막히지만 우회하면 노출될 수 있음 |
| 우회 경로 | 샌드박스가 적용되지 않으면 git 명령어나 스크립트 등 하위 프로세스로 읽을 수 있음 | 스크립트 안의 git 실행, `/usr/bin/git`처럼 다른 형태의 호출, `.git` 파일 직접 읽기 |

git 명령어를 쓸 수 없으면 git에 의존하는 다음 Claude Code 명령어도 제대로 동작하지 않을 수 있음.

- 변경 사항 확인과 리뷰: `/diff`, `/code-review`, `/simplify`, `/security-review`
  - `/code-review`와 `/simplify`는 `/code-review <path>`처럼 경로를 지정하면 변경 사항 대신 해당 파일을 리뷰할 수 있음.
- 커밋, 푸시, PR 작업: `/ship`, `/steward`, `/autofix-pr`
- worktree 작업: `/batch`

## 명령어와 세션

- `/simplify`: sub-agent를 띄워 코드를 리뷰하고 수정까지 함. 버그를 찾는 것이 아니라 중복 제거, 단순화 등 품질만 다룸.
  - 작업 단위가 끝날 때마다 실행하면 좋음. 변경 범위가 작아 수정 내용을 확인하기 쉽고 불필요한 코드 위에 다음 작업이 쌓이지 않음.
- `/code-review`: 변경 사항에서 버그를 찾아 보고함. `--fix`를 붙이면 수정까지 함.
  - PR을 올리기 전에 실행하면 좋음. 전체 변경 사항을 한 번에 검토하므로 작업 단위 사이에서 생긴 버그도 찾을 수 있고 리뷰어가 보기 전에 고칠 수 있음.
- `/btw`: 물어본 대화를 별도 세션으로 fork할 수 있음. main 대화와 fork 대화를 모두 추적할 수 있고 Git을 사용 중이면 git worktree로 대화마다 변경 사항이 관리됨.
- `/tasks`: 백그라운드 작업을 확인함. "~하는 중"이라고 보고했는데 작업이 없는 경우가 종종 있음. 이때는 계속 진행하라고 말하면 됨.
- 세션 (대화 기록): `claude --continue` (가장 최근 세션)나 `claude --resume` (목록에서 선택)으로 재개함. 로컬에 저장되므로 다른 기기에서 사용하려면 세션이 열려 있는 PC에 접근해야 함. 기본 저장 기간은 30일이고 더 오래 남기려면 보관함에 둬야 함.
- 디버깅: `--debug` 옵션으로 실행하면 `~/.claude/debug`에 로그 파일이 생성됨. 최신 로그의 symlink는 `~/.claude/debug/latest`.

Claude Code가 백그라운드에서 작업하는 방법은 두 가지임.

- **명령만 백그라운드에서 실행**: 사용자는 명령이 끝나기를 기다리지 않고 같은 세션에서 Claude와 대화를 이어갈 수 있음.
- **[세션 전체](https://code.claude.com/docs/en/agent-view)를 백그라운드에서 실행**: 사용자가 터미널을 닫아도 Claude가 작업을 계속함.

| 구분 | [명령](https://code.claude.com/docs/en/interactive-mode#background-bash-commands), sub-agent | 세션 전체 |
| --- | --- | --- |
| 실행 중인 작업을 백그라운드로 전환하는 방법 | `Ctrl+B` (tmux에서는 두 번) | `/bg` 또는 빈 입력창에서 `←` |
| 처음부터 백그라운드에서 시작하는 방법 | Claude에게 요청 | `claude --bg "<prompt>"` |
| 백그라운드 작업을 확인하는 방법 | 입력창 아래의 작업 목록 또는 `/tasks` | `claude agents` |
| 동작 원리 | Claude Code가 명령을 비동기로 실행하고 작업 ID를 바로 돌려받음 | 터미널과 분리된 supervisor 프로세스 (`claude daemon`)가 세션을 실행함 |
| 사용자가 Claude Code를 종료하면 | 명령도 함께 종료됨 | 세션은 계속 실행됨 |

백그라운드 세션을 사용할 때 주의할 점:

- 백그라운드 세션은 클라우드가 아니라 사용자의 PC에서 실행됨. PC가 절전 상태에서 깨어나면 세션이 이어지지만 PC를 끄면 세션이 중단됨.
- 백그라운드 세션도 구독 사용량을 소모함.
- `/bg`로 전환한 세션은 원래 폴더의 파일을 계속 수정함. 사용자가 같은 파일을 직접 고치면 Claude의 수정과 충돌할 수 있음.
- `claude --bg`로 시작한 세션은 Git 저장소라면 기본적으로 별도 git worktree에서 파일을 수정함.

## 플러그인

플러그인은 스킬과 커넥터의 집합임. 커넥터는 외부 앱의 데이터를 읽거나 작업을 실행하는 도구이고 인증 정보가 필요할 수 있음.

| 추가한 곳 | 사용 범위 |
| --- | --- |
| Claude | 계정 내 모든 서비스에서 공유 |
| Claude Code 등 개별 서비스 | 로컬에서만 사용 |

최소한의 보안 조치로 되도록 다음 플러그인만 설치:

- [Claude 공식 플러그인](https://github.com/anthropics/claude-plugins-official)
- Claude marketplace에 등록된 공식 플러그인
- [그 외 공식 플러그인](https://github.com/VoltAgent/awesome-agent-skills)

claudecode.nvim을 사용하면 Neovim에 열려 있는 버퍼의 LSP 진단을 Claude Code가 확인할 수 있음.
서버가 전체 진단을 보내는지 확인하려면 Neovim에서 `:lua =vim.diagnostic.get()`를 실행함. 연 적 없는 파일의 진단도 목록에 나오면 전체 진단을 보내고 있는 것임.

## 요금과 이용 정책

- **구독 (Pro, Max 등)**: claude.ai, 데스크톱 및 모바일 앱, Claude Code 같은 Anthropic 자체 클라이언트에서만 사용 가능.
- **API key**: 3rd-party에 LLM provider로 연결하는 방식이며 usage-based pricing이 적용됨.

이 정책을 우회하는 것은 이용 약관 위반임.

## 부록: 로컬 LLM (llama.cpp)

CPU 환경에서는 성능이 10 token/s 정도라서 실무적인 모델을 쓰면 주석 후보 생성에 몇 분이 걸림.

- llama.cpp: 추론 엔진 자체
- Ollama: llama.cpp wrapper

```bash
# Install llama
curl -LsSf https://llama.app/install.sh | sh

# Download model suggested in llama.vim and llama.vscode plugins
#   https://huggingface.co/collections/ggml-org/llamavim
llama download -hf ggml-org/Qwen3-Coder-30B-A3B-Instruct-Q8_0-GGUF
llama download -hf ggml-org/Qwen2.5-Coder-1.5B-Q8_0-GGUF

# Start llama_server in router mode (default port: 9931)
llama serve -c 8192

# List cached models
ls -d ~/.cache/huggingface/hub/models--*
```
