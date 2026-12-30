#!/bin/sh

DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)" || exit 1
CONFIG_DIR="$HOME/.config/"

echo "Setting up Starship Prompt."

if ! command -v starship > /dev/null 2>&1; then
  starship_installer="$(curl -fsSL https://starship.rs/install.sh)" || exit 1
  printf '%s\n' "$starship_installer" | sh -s -- -y || exit 1
fi

echo "📋️ Copying starship prompt templates..."
mkdir -p "$CONFIG_DIR" || exit 1
cp "$DIR/starship.toml" "$CONFIG_DIR"
