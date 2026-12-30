#!/bin/sh

DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)" || exit 1
ALACRITTY_DIR="$HOME/.config/alacritty"

echo "Setting up Alacritty."

echo "📋️ Copying alacritty settings..."
mkdir -p "$ALACRITTY_DIR" || exit 1
cp "$DIR"/*.toml "$ALACRITTY_DIR"
