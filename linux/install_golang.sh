#!/usr/bin/env bash
set -euo pipefail

VERSION=1.27.5
OS=linux
ARCH=amd64
TARGET=/usr/local/go-$VERSION
FISH_LOCAL=$HOME/.config/fish.local.fish

add_line() {
  grep -qxF "$1" "$FISH_LOCAL" 2>/dev/null || echo "$1" >> "$FISH_LOCAL"
}

if [ ! -x "$TARGET/bin/go" ]; then
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  curl -fL "https://go.dev/dl/go$VERSION.$OS-$ARCH.tar.gz" -o "$tmp/go.tar.gz"
  tar -xzf "$tmp/go.tar.gz" -C "$tmp"
  sudo rm -rf "$TARGET"
  sudo cp -r "$tmp/go" "$TARGET"
fi

add_line "set -gx GOPATH $HOME/projects/go"
add_line "fish_add_path -g $HOME/projects/go/bin $TARGET/bin"

"$TARGET/bin/go" version
