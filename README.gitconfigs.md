# Gitconfigs

See [git-config](https://git-scm.com/docs/git-config) for more information. (`git help config` in CLI)

## Local gitconfig examples

See [git-config#_conditional_includes](https://git-scm.com/docs/git-config#_conditional_includes) for more information.

### ~/.gitconfigs/.gitconfig
```gitconfig
[includeIf "gitdir:~/repository/A"]
	path = configA.inc
[includeIf "hasconfig:remote.*.url:https://example.com/**"]
	path = configB.inc
```

### ~/.gitconfigs/{config}.inc
```gitconfig
# Set the private key path (also available with public key path if the corresponding private key is present on ssh-agent)
[core]
	sshCommand = ssh -i ~/.ssh/...

# Set the private key path or public key prefixed with key::
[user]
	email = user@example.com
	signingKey = key::ssh-ed25519 AAAA...

# Sign commits and tags with the SSH key above.
[gpg]
	format = ssh
[gpg "ssh"]
	allowedSignersFile = ~/.allowed_signers
[commit]
	gpgSign = true
[tag]
	gpgSign = true
```

## Signoff

Signoff는 커밋할 때 `git commit -s`로 추가하고 기존 커밋에는 `git rebase --signoff`로 추가.

Git hook이나 `format.signOff` (`git format-patch` 전용)로 signoff를 자동 추가할 수도 있지만 권장하지 않음.
Git 공식 문서는 signoff 추가가 "의식적인 행위" (*conscious act*)여야 한다고 명시함.
Hook으로 넣는 것도 `commit-msg.sample`에는 "*bad idea in general*", `prepare-commit-msg.sample`에는 "*rarely a good idea*"라고 적혀 있음.

자동 추가를 피해야 하는 이유:

- **법적 보증**: 리눅스 등 일부 프로젝트에서 signoff는 [Developer Certificate of Origin](https://developercertificate.org/) (DCO)에 동의한다는 표시임. 자동으로 추가하면 회사 코드나 출처가 불분명한 코드에도 이 보증이 붙음.
- **개인 정보 노출**: 이름과 이메일이 들어간 기여 기록이 영구히 공개될 수 있음.
  - Github의 경우 설정에서 "Block command line pushes that expose my email" 옵션이 있지만 커밋의 author 이메일 필드에 대해서만 방지함.

또한 signoff는 단순한 텍스트라 사칭할 수 있음. 본인 증명이 필요하면 `git commit -S`, `git tag -s` 등으로 GPG나 SSH 서명 추가.

### 서명

커밋 서명 용도로는 SSH 서명으로 충분함. OpenPGP 표준을 요구하는 프로젝트에 기여할 때만 GPG 서명 사용.

| 구분 | GPG | SSH |
|---|---|---|
| 용도 | 메일, 패키지, 커밋 서명 등 | SSH 인증, 커밋 서명 등 |
| 서명 시각 | 서명에 포함 | 서명에 없음 (Git은 커밋 시각으로 유효기간 확인) |
| 만료일 | 공개키에 포함 | 검증하는 쪽의 `allowedSignersFile`에 기록 (SSH 인증서는 자체 포함) |
| 폐기 | 소유자가 서명한 폐기 정보를 키 서버에 배포 | 검증하는 쪽의 `gpg.ssh.revocationFile`에 기록 |
| 신뢰 | Web of trust (서로의 키에 서명) | Web of trust 없음. 검증자가 서명자의 공개키를 직접 등록하거나 서명자에게 인증서를 발급한 CA를 신뢰 |

GPG의 장점에도 한계가 있음:

- **키 소유자 확인**: 키 서버는 배포만 담당하므로 가짜 키가 올라올 수 있음. Web of trust도 서명해 준 사람을 믿어야 하므로 결국 다른 경로로 지문 (fingerprint)을 확인해야 함.
- **폐기 정보 전파**: 상대가 폐기 정보를 받지 못하면 유출된 키가 계속 유효해 보임. 만료일을 짧게 잡고 주기적으로 연장해야 피해 기간이 제한됨.

따라서 만료일을 꾸준히 관리하지 않거나 검증 결과 (GitHub의 Verified 표시)에 의존한다면 GPG를 쓸 이점이 거의 없음.

GitHub에 SSH 키 등록

- 같은 계정에서는 키 하나를 authentication key와 signing key로 모두 등록할 수 있음. Verified 표시를 받으려면 signing key로 등록해야 함.
- 다른 계정에 이미 등록된 authentication key와 signing key는 모두 [다른 계정에 등록할 수 없음](https://docs.github.com/en/authentication/troubleshooting-ssh/error-key-already-in-use). 특히 authentication key는 SSH 접속 시 모두 `git` 사용자로 접속하므로 등록된 키를 기준으로 계정을 구분하기 때문임.

GitHub에 등록된 공개키 조회 (로그인 없이 누구나 조회 가능)

| 키 종류 | 텍스트 | JSON API |
|---|---|---|
| SSH authentication key | `https://github.com/<username>.keys` | `https://api.github.com/users/<username>/keys` |
| SSH signing key | 없음 | `https://api.github.com/users/<username>/ssh_signing_keys` |
| GPG key | `https://github.com/<username>.gpg` | `https://api.github.com/users/<username>/gpg_keys` |
