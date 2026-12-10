#!/bin/sh
# ProofVisor daemon installer.
#
# What this does, in order:
#   1. Detects your platform. For Linux (x86_64/aarch64, static musl
#      binaries that work across Ubuntu, Debian, Alpine, and WSL) and
#      macOS (arm64/x86_64), it downloads the prebuilt release binaries
#      from ProofVisorAI/proofvisor-releases, verifies the SHA-256
#      checksum, installs `proofvisord` + `pvctl`, and smoke-runs them
#      to prove they execute on your system.
#   2. For unsupported platforms (or Windows native .zip downloads),
#      prints the supported targets and release download links:
#        https://github.com/ProofVisorAI/proofvisor-releases/releases
#        https://proofvisor.com/PLATFORMS.md
#   3. Prints the guided next steps (`pvctl site-rules` and `pvctl setup`).
#
# Environment overrides:
#   PV_VERSION=0.2.2       release to install (default: pinned below)
#   PV_INSTALL_DIR=~/bin   where prebuilt binaries land
#
# Nothing here touches your shell profile, sudo, or anything outside
# the install directory. Uninstall: remove `proofvisord` and `pvctl`
# from the install directory.
set -eu

RELEASE_REPO="https://github.com/ProofVisorAI/proofvisor-releases"
# Pinned to the latest published release; bump alongside each tag.
PV_VERSION="${PV_VERSION:-0.2.2}"

say()  { printf '\033[1m%s\033[0m\n' "$*"; }
note() { printf '  %s\n' "$*"; }

say "ProofVisor installer"

# Platform -> release target triple
os="$(uname -s 2>/dev/null || echo unknown)"
arch="$(uname -m 2>/dev/null || echo unknown)"
target=""
case "$os/$arch" in
  # Static musl builds run across Linux distros regardless of glibc version.
  Linux/x86_64)          target="x86_64-unknown-linux-musl" ;;
  Linux/aarch64)         target="aarch64-unknown-linux-musl" ;;
  Linux/arm64)           target="aarch64-unknown-linux-musl" ;;
  Darwin/arm64)          target="aarch64-apple-darwin" ;;
  Darwin/x86_64)         target="x86_64-apple-darwin" ;;
  *)                     target="" ;;
esac

print_supported_platforms() {
  note "Supported prebuilt targets:"
  note "  - Linux x86_64 / aarch64 (static musl; works on Ubuntu, Debian, Alpine, WSL)"
  note "  - macOS arm64 (Apple Silicon) / x86_64 (Intel)"
  note "  - Windows x64 (.zip archive)"
  note ""
  note "Download release archives manually:"
  note "  ${RELEASE_REPO}/releases"
  note "Platform details:"
  note "  https://proofvisor.com/PLATFORMS.md"
}

install_prebuilt() {
  if ! command -v tar >/dev/null 2>&1; then
    note "'tar' is missing; install it (e.g. dnf/zypper/apt install tar) and re-run."
    return 1
  fi
  stage="proofvisor-${PV_VERSION}-${target}"
  url="${RELEASE_REPO}/releases/download/v${PV_VERSION}/${stage}.tar.gz"
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  say "Downloading prebuilt binaries (${target}, v${PV_VERSION}) ..."
  if ! curl -fsSL "$url" -o "$tmp/pkg.tar.gz" || ! curl -fsSL "$url.sha256" -o "$tmp/pkg.sha256"; then
    note "Download failed from ${url}"
    return 1
  fi
  # Verify the checksum before anything is extracted or executed.
  expected="$(awk '{print $1}' "$tmp/pkg.sha256")"
  if command -v shasum >/dev/null 2>&1; then
    actual="$(shasum -a 256 "$tmp/pkg.tar.gz" | awk '{print $1}')"
  elif command -v sha256sum >/dev/null 2>&1; then
    actual="$(sha256sum "$tmp/pkg.tar.gz" | awk '{print $1}')"
  else
    note "no shasum/sha256sum available; refusing unverified binaries"
    return 1
  fi
  if [ "$expected" != "$actual" ]; then
    say "Checksum MISMATCH; refusing to install."
    note "expected: $expected"
    note "actual:   $actual"
    exit 1
  fi
  # NOTE: this function runs as an `if` condition, which suspends
  # `set -e` for its whole body (POSIX). Guard every step explicitly.
  tar -xzf "$tmp/pkg.tar.gz" -C "$tmp" || {
    note "archive extraction failed"
    return 1
  }
  if [ -n "${PV_INSTALL_DIR:-}" ]; then dest="$PV_INSTALL_DIR"
  elif [ -d "$HOME/.cargo/bin" ]; then dest="$HOME/.cargo/bin"
  else dest="$HOME/.local/bin"; fi
  mkdir -p "$dest" || {
    note "cannot create $dest"
    return 1
  }
  install -m 0755 "$tmp/$stage/proofvisord" "$tmp/$stage/pvctl" "$dest/" || {
    note "copying binaries into $dest failed"
    return 1
  }
  # Smoke-run what we just installed to prove the binaries execute here.
  if ! "$dest/pvctl" --version >/dev/null 2>&1 || ! "$dest/proofvisord" --version >/dev/null 2>&1; then
    note "installed binaries do not run on this system (libc/architecture mismatch)"
    rm -f "$dest/pvctl" "$dest/proofvisord"
    return 1
  fi
  say "Installed to $dest (checksum verified, binaries smoke-tested)."
  case ":$PATH:" in
    *":$dest:"*) ;;
    *) note "add it to your PATH:  export PATH=\"$dest:\$PATH\"" ;;
  esac
  return 0
}

if [ -z "$target" ]; then
  say "No prebuilt archive matches this platform (${os}/${arch})."
  print_supported_platforms
  exit 1
fi

if ! install_prebuilt; then
  say "Prebuilt installation failed for ${target} (v${PV_VERSION})."
  print_supported_platforms
  exit 1
fi

note "Start zero-config Site Rules + Local Dashboard:"
note ""
note "  pvctl site-rules"
note ""
note "Or run the guided full proxy setup:"
note ""
note "  pvctl setup"
note ""
note "It writes proofvisor.toml, checks your provider key, and prints"
note "the localhost URL to point your AI app at. To send evidence to"
note "the hosted console, create a deployment there (Deployments -> New"
note "deployment), export the PV_CONSOLE_* variables it shows, and run"
note "  pvctl console-sync --watch"
note ""
note "Site Rules: https://proofvisor.com/site-rules/  |  Console: https://proofvisor.com/app/"
