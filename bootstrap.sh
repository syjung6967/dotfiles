#!/usr/bin/env bash
set -euo pipefail

ARCH=$(uname -m)

apt_updated=0
apt_install() {
	[ "$apt_updated" -eq 1 ] || { sudo apt-get update; apt_updated=1; }
	sudo apt-get install -y "$@"
}

summary=()

# ensure <name> <command> <version cmd> <install cmd>
ensure() {
	local status="already installed"
	if ! command -v "$2" >/dev/null; then
		echo "==> Installing $1..."
		eval "$4"
		status="newly installed"
	fi
	local ver; ver=$(eval "$3")
	echo "==> $1 $status ($ver)"
	summary+=("$(printf '%-14s %-18s %s' "$1" "$status" "$ver")")
}

ensure "Git"         git         "git --version | awk '{print \$3}'" \
	"apt_install git"
ensure "diff-highlight" diff-highlight "echo 'n/a (git contrib)'" \
	"sudo chmod +x /usr/share/doc/git/contrib/diff-highlight/diff-highlight; sudo ln -sf /usr/share/doc/git/contrib/diff-highlight/diff-highlight /usr/local/bin/diff-highlight"
ensure "jq"         jq          "jq --version | sed 's/^jq-//'" \
	"apt_install jq"
ensure "ripgrep"     rg          "rg --version | awk 'NR==1{print \$2}'" \
	"apt_install ripgrep"
ensure "fd"          fdfind      "fdfind --version | awk '{print \$2}'" \
	"apt_install fd-find"
ensure "gdu"         gdu         "gdu --version | awk '/^Version:/{print \$2}'" \
	"apt_install gdu"
ensure "ShellCheck"  shellcheck  "shellcheck --version | awk '/^version:/{print \$2}'" \
	"apt_install shellcheck"
ensure "bubblewrap"  bwrap       "bwrap --version | awk '{print \$2}'" \
	"apt_install bubblewrap"
ensure "socat"       socat       "socat -V | awk '/^socat version/{print \$3}'" \
	"apt_install socat"
ensure "Neovim"     nvim        "nvim --version | awk 'NR==1{print \$2}'" \
	"curl -fLo /tmp/nvim.deb https://github.com/neovim/neovim-releases/releases/download/stable/nvim-linux-${ARCH}.deb; apt_install /tmp/nvim.deb; rm -f /tmp/nvim.deb"
ensure "Claude Code" claude      "claude --version | awk '{print \$1}'" \
	"curl -fSL https://claude.ai/install.sh | bash"

echo
echo "==> Summary"
printf '  %s\n' "${summary[@]}"

echo
if [ "${BASH_ALIASES_LOADED:-}" = "1" ]; then
	echo "==> ~/.bash_aliases is loaded (BASH_ALIASES_LOADED=1)"
else
	echo "==> WARNING: ~/.bash_aliases is not loaded in the current shell (BASH_ALIASES_LOADED unset)." >&2
	echo "    Check that ~/.bashrc sources ~/.bash_aliases, then run: source ~/.bashrc && lnk bootstrap" >&2
fi
