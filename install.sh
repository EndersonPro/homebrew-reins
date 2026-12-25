#!/bin/sh
# Install Reins on macOS or Linux and pair a phone, in one step:
#
#   curl -fsSL https://raw.githubusercontent.com/EndersonPro/homebrew-reins/main/install.sh | sh
#
# It downloads reins-hook, checks it, puts it in ~/.local/bin and runs
# `reins-hook setup`, which does the rest and asks before touching anything of
# the system's. Run it again to update.
#
#   REINS_HOOK_VERSION=0.14.0   another version than the latest
#   INSTALL_DIR=/usr/local/bin  another place
#   REINS_NO_SETUP=1            only install
set -eu

REPO="EndersonPro/homebrew-reins"
VERSION="${REINS_HOOK_VERSION:-}"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"

# Who may sign a release. scripts/embed-release-keys.sh writes it.
RELEASE_KEYS="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBSDUtfOdLcySFUdGbPkd7hzegMBEMv99oyXWgcVHIP+ reins-release"

err() { printf 'error: %s\n' "$*" >&2; exit 1; }

# All of it is read before any of it runs: a download cut short does nothing.
main() {
  command -v tar >/dev/null 2>&1 || err "tar is required"
  if command -v curl >/dev/null 2>&1; then
    fetch_to() { curl -fsSL --retry 2 "$1" -o "$2"; }
  elif command -v wget >/dev/null 2>&1; then
    fetch_to() { wget -qO "$2" "$1"; }
  else
    err "curl or wget is required"
  fi

  case "$(uname -s)" in
    Linux)  os="Linux" ;;
    Darwin) os="Darwin" ;;
    *) err "this installs on macOS and Linux; on Windows use Scoop: https://github.com/$REPO" ;;
  esac
  case "$(uname -m)" in
    x86_64|amd64)  arch="x86_64" ;;
    arm64|aarch64) arch="arm64" ;;
    *) err "unsupported processor: $(uname -m)" ;;
  esac
  # A shell under Rosetta says Intel on an Apple chip.
  if [ "$os" = Darwin ] && [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || echo 0)" = 1 ]; then
    arch="arm64"
  fi

  if [ -z "$VERSION" ]; then
    base="https://github.com/$REPO/releases/latest/download"
  else
    base="https://github.com/$REPO/releases/download/v${VERSION#v}"
  fi
  asset="reins-hook_${os}_${arch}.tar.gz"

  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT

  printf 'Downloading Reins... '
  fetch_to "$base/$asset" "$tmp/$asset" & download=$!
  fetch_to "$base/checksums.txt" "$tmp/checksums.txt" || err "could not download $base/checksums.txt"
  wait "$download" || err "could not download $base/$asset"

  if [ -n "$RELEASE_KEYS" ]; then
    # OpenSSH before 8.1 cannot check one, and says it has no such option.
    if command -v ssh-keygen >/dev/null 2>&1 && ! ssh-keygen -Y check 2>&1 | grep -qiE '(unknown|illegal|invalid|unrecognized) option'; then
      fetch_to "$base/checksums.txt.sig" "$tmp/checksums.txt.sig" || err "this release is not signed, so it was not installed"
      printf '%s\n' "$RELEASE_KEYS" | sed 's/^/release /' > "$tmp/allowed"
      ssh-keygen -Y verify -f "$tmp/allowed" -I release -n reins-hook-release \
        -s "$tmp/checksums.txt.sig" < "$tmp/checksums.txt" >/dev/null 2>&1 \
        || err "the signature of this release does not match, so it was not installed"
    else
      printf '\nThere is no ssh-keygen here that can check who signed this release; only its checksum is checked.\n'
    fi
  fi

  expected="$(awk -v f="$asset" '$2 == f { print $1 }' "$tmp/checksums.txt")"
  [ -n "$expected" ] || err "no checksum for $asset"
  if command -v sha256sum >/dev/null 2>&1; then
    actual="$(sha256sum "$tmp/$asset" | awk '{print $1}')"
  elif command -v shasum >/dev/null 2>&1; then
    actual="$(shasum -a 256 "$tmp/$asset" | awk '{print $1}')"
  else
    err "sha256sum or shasum is required to check the download"
  fi
  [ "$expected" = "$actual" ] || err "the download is damaged: its checksum does not match"

  tar -xzf "$tmp/$asset" -C "$tmp" reins-hook
  mkdir -p "$INSTALL_DIR"
  chmod 755 "$tmp/reins-hook"
  # Beside it and then over it: a gateway that is running keeps its own copy.
  cp "$tmp/reins-hook" "$INSTALL_DIR/.reins-hook.new"
  mv -f "$INSTALL_DIR/.reins-hook.new" "$INSTALL_DIR/reins-hook"
  rm -rf "$tmp"
  printf 'done\n'

  case ":$PATH:" in
    *":$INSTALL_DIR:"*) ;;
    *) printf 'To run reins-hook by name later, add this to your shell profile:\n  export PATH="%s:$PATH"\n' "$INSTALL_DIR" ;;
  esac

  # The script itself is this shell's input, so setup is given the terminal.
  if [ -z "${REINS_NO_SETUP:-}" ] && (exec </dev/tty) 2>/dev/null; then
    exec "$INSTALL_DIR/reins-hook" setup </dev/tty
  fi
  printf '\nNow run:\n  %s setup\n' "$INSTALL_DIR/reins-hook"
}

main
