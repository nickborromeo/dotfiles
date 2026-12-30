#!/bin/sh

DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)" || exit 1

echo "Setting up Bash"

if [ ! -d "$HOME/.bash" ]; then
  ln -s "$DIR" "$HOME/.bash"
fi
