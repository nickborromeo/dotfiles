#!/bin/sh

DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)" || exit 1
MUX_DIR="$HOME/.config/tmuxinator"

echo "📋️ Copying tmuxinator templates..."
mkdir -p "$MUX_DIR" || exit 1
cp "$DIR"/config/tmuxinator/*.yml "$MUX_DIR" || exit 1

# Install tmuxinator
if ! command -v tmuxinator > /dev/null 2>&1; then
  echo "Install tmuxinator..."
  sudo gem install tmuxinator || exit 1
fi

# Install theme
THEME_DIR="$HOME/.config/tmux/plugins/catppuccin"
if [ ! -d "$THEME_DIR/tmux" ]; then
  mkdir -p "$THEME_DIR" || exit 1
  git clone -b v2.1.3 https://github.com/catppuccin/tmux.git "$THEME_DIR/tmux"
fi
