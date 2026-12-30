#!/bin/sh

DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)" || exit 1
GHOSTTY_DIR="$HOME/.config/ghostty"
OS="$(uname)"

if [ "$OS" = "Darwin" ]; then
  echo "Setting up Ghostty."
  
  echo "📋️ Copying ghostty settings..."
  mkdir -p "$GHOSTTY_DIR" || exit 1
  cp "$DIR/config" "$GHOSTTY_DIR"
fi
