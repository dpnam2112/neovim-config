#!/usr/bin/env bash
# Install (or update) prebuilt binaries this Neovim config depends on.
#
#   ./scripts/install-deps.sh            # install missing / outdated tools
#   ./scripts/install-deps.sh --force    # reinstall everything
#   BIN_DIR=/usr/local/bin ./scripts/install-deps.sh
#
# Tools: tree-sitter (nvim-treesitter), fzf (fzf-lua, fzf.vim)
set -euo pipefail

BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
FORCE=0
[[ "${1:-}" == "--force" ]] && FORCE=1

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m ok\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarn\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31merror\033[0m %s\n' "$*" >&2; exit 1; }

for cmd in curl tar gunzip install; do
  command -v "$cmd" >/dev/null || die "missing required command: $cmd"
done

[[ "$(uname -s)" == "Linux" ]] || die "only Linux is supported"
case "$(uname -m)" in
  x86_64 | amd64) TS_ARCH=x64;   FZF_ARCH=amd64 ;;
  aarch64 | arm64) TS_ARCH=arm64; FZF_ARCH=arm64 ;;
  *) die "unsupported CPU architecture: $(uname -m)" ;;
esac

mkdir -p "$BIN_DIR"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# Latest release tag (e.g. v0.25.3), read from GitHub's redirect.
# Avoids the GitHub API, so there are no rate limits.
latest_tag() {
  curl -fsSLI -o /dev/null -w '%{url_effective}' \
    "https://github.com/$1/releases/latest" | sed 's#.*/tag/##'
}

# Installed version of a tool in BIN_DIR, or empty if missing.
installed_version() {
  [[ -x "$BIN_DIR/$1" ]] || return 0
  "$BIN_DIR/$1" --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -n1
}

# Returns 0 if the tool needs (re)installing.
needs_install() {
  local name=$1 want=$2 have
  have="$(installed_version "$name")"
  if [[ $FORCE -eq 0 && "$have" == "$want" ]]; then
    ok "$name $have is up to date"
    return 1
  fi
  info "installing $name $want${have:+ (was $have)}"
}

install_tree_sitter() {
  local tag ver
  tag="$(latest_tag tree-sitter/tree-sitter)"; ver="${tag#v}"
  needs_install tree-sitter "$ver" || return 0
  curl -fsSL "https://github.com/tree-sitter/tree-sitter/releases/download/$tag/tree-sitter-linux-$TS_ARCH.gz" \
    | gunzip > "$TMP/tree-sitter"
  install -m 755 "$TMP/tree-sitter" "$BIN_DIR/tree-sitter"
  ok "tree-sitter $(installed_version tree-sitter)"
}

install_fzf() {
  local tag ver
  tag="$(latest_tag junegunn/fzf)"; ver="${tag#v}"
  needs_install fzf "$ver" || return 0
  curl -fsSL "https://github.com/junegunn/fzf/releases/download/$tag/fzf-$ver-linux_$FZF_ARCH.tar.gz" \
    | tar -xz -C "$TMP" fzf
  install -m 755 "$TMP/fzf" "$BIN_DIR/fzf"
  ok "fzf $(installed_version fzf)"
}

install_tree_sitter
install_fzf

# --- Post-install checks ----------------------------------------------------
# nvim-treesitter compiles each parser locally, so a C compiler is required.
if ! command -v cc >/dev/null && ! command -v gcc >/dev/null && ! command -v clang >/dev/null; then
  warn "no C compiler found; nvim-treesitter needs gcc or clang to build parsers"
fi

if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
  warn "$BIN_DIR is not on your PATH; add it in your shell rc file (e.g. ~/.zshrc)"
fi

# Warn about other copies that would shadow the ones we installed.
for tool in tree-sitter fzf; do
  found="$(command -v "$tool" || true)"
  if [[ -n "$found" && "$found" != "$BIN_DIR/$tool" ]]; then
    warn "$tool on PATH resolves to $found, not $BIN_DIR/$tool"
  fi
done

info "done"
