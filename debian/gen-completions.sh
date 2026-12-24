#!/bin/sh
# Generate kubelogin's shell completions into a package root.
#
# Usage: gen-completions.sh <kubelogin-binary> <package-root>
#
# Used by build_debian.sh (Docker path) and debian/rules (source path), so the
# two packages ship identical completions. Upstream ships none in its release
# zips; "kubelogin completion <shell>" prints cobra's scripts.
set -eu

KUBELOGIN=$1
ROOT=$2

# Keep anything kubelogin might write (kubeconfig lookups, caches) out of the
# builder's home.
FAKE_HOME=$(mktemp -d)
trap 'rm -rf "$FAKE_HOME"' EXIT
run() {
    HOME="$FAKE_HOME" XDG_CACHE_HOME="$FAKE_HOME/.cache" XDG_CONFIG_HOME="$FAKE_HOME/.config" \
        KUBECONFIG="$FAKE_HOME/kubeconfig" "$KUBELOGIN" "$@"
}

BASH_DIR="$ROOT/usr/share/bash-completion/completions"
ZSH_DIR="$ROOT/usr/share/zsh/vendor-completions"
FISH_DIR="$ROOT/usr/share/fish/vendor_completions.d"
mkdir -p "$BASH_DIR" "$ZSH_DIR" "$FISH_DIR"

run completion bash > "$BASH_DIR/kubelogin"
run completion zsh  > "$ZSH_DIR/_kubelogin"
run completion fish > "$FISH_DIR/kubelogin.fish"

# Fail loudly if the output is empty or not what the shells expect.
grep -q '__start_kubelogin kubelogin$' "$BASH_DIR/kubelogin"
grep -q '^#compdef kubelogin$' "$ZSH_DIR/_kubelogin"
grep -q '^complete -c kubelogin ' "$FISH_DIR/kubelogin.fish"

chmod 644 "$BASH_DIR/kubelogin" "$ZSH_DIR/_kubelogin" "$FISH_DIR/kubelogin.fish"
