> [!IMPORTANT]
> **민감한 정보(토큰, 비밀번호, 개인 키 등)는 절대 저장소에 올리지 말 것**

## 참고 자료

- [dotfiles.github.io - Utilities](https://dotfiles.github.io/utilities/)
- [Best way to manage your dotfiles](https://medium.com/@simontoth/best-way-to-manage-your-dotfiles-2c45bb280049)
- [예시 저장소](https://dotfiles.github.io/inspiration/)
  - Well-organized dotfiles: [webpro/dotfiles](https://github.com/webpro/dotfiles)
  - Nix: [notusknot/dotfiles-nix](https://github.com/notusknot/dotfiles-nix)

## 관리 방식

일반적으로 **Git + 패키지 관리자** 조합으로 dotfiles를 관리한다.

- 패키지 관리자는 dotfiles가 가정하는 패키지 버전을 맞추기 위해 사용한다.
- Dotfiles를 사용하는 환경 (**패키지 버전, 운영체제 배포판, 패키지 관리자**)를 고려한 분기 처리를 해야 한다.

Git을 직접 다루고 싶지 않다면 dotfiles manager를 사용할 수 있다. ([비교표](https://www.chezmoi.io/comparison-table/))

- [lnk](https://github.com/yarlson/lnk): Git wrapper에 가까운 도구. 심볼릭 링크 기반으로 관리한다. (`~/.vimrc` → `~/.config/lnk/.vimrc`)
  - [GitHub Codespaces](https://docs.github.com/codespaces/setting-your-user-preferences/personalizing-github-codespaces-for-your-account#dotfiles)에서도 심볼링 링크 기반으로 관리
- [mackup](https://github.com/lra/mackup): 앱별로 관리할 config 경로 목록이 미리 정의되어 있어 해당 파일들을 쉽게 동기화할 수 있다. ([neovim 예시](https://github.com/lra/mackup/blob/master/src/mackup/applications/neovim.cfg))
- [dotdrop](https://github.com/deadc0de6/dotdrop): profile 기능이 충실한 dotfiles

## 패키지 관리자 역할 분담

패키지 관리자들은 대체로 자신이 관리하는 경로를 `PATH` 최상위에 두려 한다. 따라서 같은 패키지를 여러 패키지 관리자로 중복 설치하지 않아야 버전 혼동이 없다.

| 패키지 관리자 | 용도 |
| --- | --- |
| APT, Homebrew, WinGet | 일반 유틸리티 (ripgrep, jq 등) |
| mise | 언어 런타임 (Node, Python, Go, Rust 등), 부수적으로 일반 유틸리티 |
| Nix | 빌드 의존성이 복잡한 도구, 일시적인 쉘 환경 |

어떤 명령이 실제로 실행되는지는 셸 내장 명령어인 `type`으로 확인한다.
alias, 함수, 내장 명령까지 구분해 보여주며 bash에서는 `-a`를 붙이면 `PATH`에 있는 같은 이름의 실행 파일을 우선순위 순으로 모두 보여주므로 중복 설치를 찾을 수 있다.

```console
$ type -a echo
echo is a shell builtin
echo is /usr/bin/echo
echo is /bin/echo
```

### mise

[mise](https://github.com/jdx/mise)는 디렉토리별로 툴 버전을 지정할 수 있는 패키지 관리자다. 다음과 같은 한계가 있다.

- 바이너리로 배포되지 않는 툴은 대부분 지원하지 않는다. (예: `gcc`는 없지만 `gcc-arm-none-eabi`는 있음)
- 미리 빌드된 바이너리를 받아오므로 시스템 라이브러리 버전이 낮으면 실행되지 않을 수 있다.
- 의존 패키지를 자동으로 설치해주지 않아 다른 패키지 관리자로 직접 설치해야 한다.

### Nix

CI/CD처럼 모든 작업에서 무결성이 보장되어야 하는 환경에서는 Nix가 최강의 도구다. 하지만 dotfiles처럼 사용자가 config를 수시로 바꾸는 용도에는 적합하지 않다.

장점

- 배포판과 무관하게 파일 한두 개로 패키지 설치와 config를 함께 명시할 수 있다.
  - Homebrew 등은 여러 배포판에서 패키지 설치는 지원하지만 config 관리는 지원하지 않는다.
- 패키지가 실행 가능한 최소 glibc 버전으로 빌드되므로 배포판이 지원하지 않는 패키지도 설치할 수 있다.

단점

- **config 작성이 번거롭다.** Nix로 config까지 작성하려면 Nix가 각 config를 어떻게 wrapping했는지 파악해야 한다. 게다가 config 설정을 지원하는 패키지 자체가 매우 적다. ([nixpkgs programs 모듈](https://github.com/NixOS/nixpkgs/tree/master/nixos/modules/programs)) 이럴 바에는 Git + 패키지 관리자가 낫다.
- **업데이트가 느리다.** 모듈 간 의존이 많아 호환성 검사에 시간이 걸리므로 새 버전이나 보안 패치 반영이 다른 패키지 저장소보다 늦다.
- **모든 작업이 느리다.** 저장소 갱신, Nix 업그레이드 등이 전반적으로 느리고 캐시를 켜도 쉘 시작에 3초 이상 걸린다. 명세된 상태와 현재 상태가 일치하는지 매번 확인하기 때문이다.
- **Flake는 홈 폴더에 두기 부적합하다.** Flake는 현재 폴더의 파일 전체를 Nix store로 복사해 격리한 뒤 작업하므로 홈 폴더에 `flake.nix`를 두면 안 된다.
- **Home Manager, devenv, devbox 등은 흔적을 많이 남긴다.** 심볼릭 링크와 내부 캐시가 많이 생긴다. 진입 장벽은 낮지만 조금만 깊이 설정하려 해도 결국 `flake.nix`를 알아야 한다.
