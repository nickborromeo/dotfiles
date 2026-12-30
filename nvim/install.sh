#!/bin/sh

DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)" || exit 1

echo "Setting up NeoVim."

if [ ! -d "$HOME/.config/nvim" ]; then
  mkdir -p "$HOME/.config" || exit 1
  ln -s "$DIR" "$HOME/.config/nvim" || exit 1
fi

if command -v nvim > /dev/null; then
  nvim --headless "+Lazy! install" +qa
else
  echo "Whooops! No Neovim!"
fi
