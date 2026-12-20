#!/usr/bin/env bash
# Installs the dotfiles in this repo on Linux.
#
# Symlinks the configs into place, copies machine-specific templates that don't exist yet
# and generates ~/.config/theme and ~/.claude/settings.json. Existing files are moved aside to <name>.dotfiles-bak.
# Safe to run repeatedly.
#
# Usage: ./install.sh [--packages]
#   --packages  also install the tools these dotfiles use (apt-based distros)
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/scripts/dotfiles.sh"

NVIM_VERSION=v0.13.0
ROFI_VERSION=2.1.2

install_neovim() {
  local arch tmp
  if [ "$(command -v nvim)" = /usr/local/bin/nvim ] &&
    [[ "$(nvim --version)" == "NVIM $NVIM_VERSION"$'\n'* ]] &&
    nvim --clean --headless -c 'lua if not pcall(require, "vim.lsp") then vim.cmd.cquit() end' -c 'qall!' >/dev/null 2>&1; then
    echo "  ok      neovim $NVIM_VERSION"
    return
  fi
  case "$(uname -m)" in
    x86_64) arch=x86_64 ;;
    aarch64) arch=arm64 ;;
    *) echo "  no Neovim build for $(uname -m); install $NVIM_VERSION yourself" >&2; return ;;
  esac
  tmp=$(mktemp -d)
  curl -fsSL "https://github.com/neovim/neovim/releases/download/$NVIM_VERSION/nvim-linux-$arch.tar.gz" | tar -xz -C "$tmp"
  sudo rm -rf "/opt/nvim-$NVIM_VERSION"
  sudo cp -r "$tmp/nvim-linux-$arch" "/opt/nvim-$NVIM_VERSION"
  sudo ln -sfn "/opt/nvim-$NVIM_VERSION/bin/nvim" /usr/local/bin/nvim
  rm -rf "$tmp"
  echo "  installed neovim $NVIM_VERSION"
}

install_tree_sitter() {
  local arch tmp
  if command -v tree-sitter >/dev/null || [ -x "$HOME/.cargo/bin/tree-sitter" ]; then
    echo "  ok      tree-sitter"
    return
  fi
  case "$(uname -m)" in
    x86_64) arch=x64 ;;
    aarch64) arch=arm64 ;;
    *) echo "  no tree-sitter build for $(uname -m); install tree-sitter-cli yourself" >&2; return ;;
  esac
  tmp=$(mktemp -d)
  curl -fsSL "https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-$arch.gz" | gunzip > "$tmp/tree-sitter"
  sudo install -m 0755 "$tmp/tree-sitter" /usr/local/bin/tree-sitter
  rm -rf "$tmp"
  echo "  installed tree-sitter"
}

install_icon_font() {
  local dir=$HOME/.local/share/fonts/NerdFontsSymbolsOnly
  if [ -d "$dir" ]; then
    echo "  ok      $dir"
    return
  fi
  mkdir -p "$dir"
  curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/NerdFontsSymbolsOnly.tar.xz | tar -xJ -C "$dir" || { rm -rf "$dir"; return 1; }
  fc-cache -f "$dir"
  echo "  installed $dir"
}

install_rofi() {
  local dir=$HOME/repos/rofi
  if [[ "$("$HOME/.local/bin/rofi" -version 2>/dev/null)" == "Version: $ROFI_VERSION"* ]]; then
    echo "  ok      rofi $ROFI_VERSION"
    return
  fi
  [ -d "$dir/.git" ] || git clone https://github.com/davatorium/rofi.git "$dir"
  git -C "$dir" fetch --tags
  git -C "$dir" checkout --quiet "$ROFI_VERSION"
  git -C "$dir" submodule update --init --recursive
  rm -rf "$dir/build"
  meson setup "$dir/build" "$dir" --prefix "$HOME/.local" --buildtype release -Dxcb=disabled -Dcheck=disabled
  ninja -C "$dir/build" install
  echo "  installed rofi $ROFI_VERSION"
}

install_packages() {
  if ! command -v apt-get >/dev/null; then
    echo "  apt-get not found; install fish, git, neovim $NVIM_VERSION, rofi $ROFI_VERSION, tree-sitter-cli, jq, ripgrep, fd and fzf yourself" >&2
    return
  fi
  sudo apt-get update
  sudo apt-get install -y fish git jq ripgrep fd-find fzf curl unzip xz-utils fontconfig build-essential python3-venv wl-clipboard gettext-base \
    sway swaylock swayidle waybar foot grim slurp brightnessctl wireplumber pavucontrol htop fonts-jetbrains-mono fonts-font-awesome \
    meson ninja-build pkg-config flex bison libglib2.0-dev libpango1.0-dev libcairo2-dev libgdk-pixbuf-2.0-dev \
    libxkbcommon-dev libwayland-dev wayland-protocols librsvg2-common
  install_neovim
  install_tree_sitter
  install_icon_font
  install_rofi
  command -v claude >/dev/null || curl -fsSL https://claude.ai/install.sh | bash
  [ "$(basename "${SHELL:-}")" = fish ] || echo "  run 'chsh -s $(command -v fish)' to make fish your login shell"
}

move_to_backup() {
  local backup="$1$BACKUP_SUFFIX"
  if [ -e "$backup" ]; then backup="$1$BACKUP_SUFFIX-$(date +%Y%m%d%H%M%S)"; fi
  mv "$1" "$backup"
  echo "  backed up $1 -> $backup"
}

install_link() {
  local source="$REPO/$1" target=$2
  if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
    echo "  ok      $target"
    return
  fi
  if [ -L "$target" ]; then
    rm "$target"
  elif [ -e "$target" ]; then
    move_to_backup "$target"
  fi
  mkdir -p "$(dirname "$target")"
  ln -s "$source" "$target"
  echo "  linked  $target -> $source"
}

if [ "${1:-}" = "--packages" ]; then
  echo "Installing packages"
  install_packages
fi

echo "Linking dotfiles"
for link in "${LINKS[@]}"; do
  install_link "${link%%|*}" "${link#*|}"
done

echo "Machine-specific files"
for file in "${LOCAL_FILES[@]}"; do
  source_file="$REPO/${file%%|*}" target=${file#*|}
  if [ -e "$target" ]; then
    echo "  ok      $target"
  else
    mkdir -p "$(dirname "$target")"
    cp "$source_file" "$target"
    echo "  created $target"
  fi
done

echo "Theme"
if command -v envsubst >/dev/null; then
  "$REPO/theme/theme"
else
  echo "  envsubst not found; install gettext-base and run $REPO/theme/theme" >&2
fi

echo "Claude Code settings"
settings=$(claude_settings)
if [ -f "$CLAUDE_SETTINGS" ] && [ "$(cat "$CLAUDE_SETTINGS")" = "$settings" ]; then
  echo "  ok      $CLAUDE_SETTINGS"
else
  if [ -e "$CLAUDE_SETTINGS" ]; then move_to_backup "$CLAUDE_SETTINGS"; fi
  mkdir -p "$(dirname "$CLAUDE_SETTINGS")"
  printf '%s\n' "$settings" > "$CLAUDE_SETTINGS"
  echo "  wrote   $CLAUDE_SETTINGS"
fi

echo "Done."
