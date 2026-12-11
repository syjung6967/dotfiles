#!/usr/bin/env bash
set -euo pipefail

# Release files use either name for the same architecture
case "$(uname -m)" in
  x86_64) arch_names=(x86_64 amd64) ;;
  aarch64) arch_names=(aarch64 arm64) ;;
  *)
    echo "==> ERROR: Unsupported architecture: $(uname -m)" >&2
    exit 1
    ;;
esac

# Remove temporary files on exit, including on failure or Ctrl+C
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

# missing <command>
missing() {
  ! command -v "$1" >/dev/null
}

# download <url with {arch}> <output file>
# Tries each name of the current architecture until one exists.
download() {
  local arch url
  for arch in "${arch_names[@]}"; do
    url=${1//"{arch}"/$arch}
    echo "==> Trying $url"
    if curl -fL -o "$2" "$url"; then
      return 0
    fi
  done
  echo "==> ERROR: Download failed for: ${arch_names[*]}" >&2
  return 1
}

# version <name> <version>
version() {
  printf '  %s: %s\n' "$1" "$2"
}

# Check that PATH includes the local install locations
for dir in "$HOME/.local/bin" /usr/local/bin; do
  case ":$PATH:" in
    *":$dir:"*) ;;
    *)
      echo "==> ERROR: $dir is not in PATH." >&2
      echo "    Add it to PATH in your shell config, then open a new terminal and run: lnk bootstrap" >&2
      exit 1
      ;;
  esac
done

# Install apt packages
apt_packages=(curl git jq ripgrep fd-find gdu shellcheck bubblewrap socat pv pbzip2 uidmap nftables)
sudo apt-get update
sudo apt-get install -y "${apt_packages[@]}"

# Install non-apt packages
if missing diff-highlight; then
  echo "==> Installing diff-highlight..."
  sudo ln -sf /usr/share/doc/git/contrib/diff-highlight/diff-highlight /usr/local/bin/diff-highlight
  sudo chmod +x "$(realpath /usr/local/bin/diff-highlight)"
fi
if missing nvim; then
  echo "==> Installing nvim..."
  download "https://github.com/neovim/neovim-releases/releases/download/stable/nvim-linux-{arch}.deb" "$TMP_DIR/nvim.deb"
  sudo dpkg -i "$TMP_DIR/nvim.deb"
fi
if missing claude; then
  echo "==> Installing claude..."
  curl -fL https://claude.ai/install.sh | bash -s stable
fi
if missing podman; then
  echo "==> Installing podman..."
  download "https://github.com/mgoltzsche/podman-static/releases/latest/download/podman-linux-{arch}.tar.gz" "$TMP_DIR/podman.tar.gz"
  tar -xzf "$TMP_DIR/podman.tar.gz" -C "$TMP_DIR"
  sudo cp -R "$TMP_DIR"/podman-linux-*/usr "$TMP_DIR"/podman-linux-*/etc /
  sudo ln -sf /usr/local/bin/podman /usr/local/bin/docker
fi

echo
echo "==> Summary"
for pkg in "${apt_packages[@]}"; do
  version "$pkg" "$(dpkg-query -W -f='${source:Upstream-Version}' "$pkg")"
done
version "diff-highlight" "n/a (git contrib)"
version "nvim"           "$(nvim --version | awk 'NR==1{print $2}')"
version "claude"         "$(claude --version | awk '{print $1}')"
version "podman"         "$(podman --version | awk '{print $3}')"

echo
if [ "${BASH_ALIASES_LOADED:-}" = "1" ]; then
  echo "==> ~/.bash_aliases is loaded (BASH_ALIASES_LOADED=1)"
else
  echo "==> WARNING: ~/.bash_aliases is not loaded in the current shell (BASH_ALIASES_LOADED unset)." >&2
  echo "    Check that ~/.bashrc sources ~/.bash_aliases, then run: source ~/.bashrc && lnk bootstrap" >&2
fi
