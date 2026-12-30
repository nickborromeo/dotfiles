#!/bin/sh

DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)" || exit 1

if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo 'Installing OhMyZsh.'
  omz_installer="$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" || exit 1
  KEEP_ZSHRC=yes RUNZSH=no CHSH=no /bin/bash -c "$omz_installer" || exit 1
fi

if [ ! -f "$HOME/.oh-my-zsh/themes/nickborromeo.zsh-theme" ]; then
  echo "Copying theme..."
  cp "$DIR/theme" "$HOME/.oh-my-zsh/themes/nickborromeo.zsh-theme" || exit 1
fi

if [ ! -f "$HOME/.zsh/aliases" ]; then
  echo "Copying aliases.."
  mkdir -p "$HOME/.zsh" || exit 1
  cp "$DIR/aliases" "$HOME/.zsh/aliases" || exit 1
fi

case "$SHELL" in
  */zsh) ;;
  *)
    zsh_path="$(command -p -v zsh)" || exit 1
    sudo chsh -s "$zsh_path" "$(whoami)" || exit 1
    ;;
esac

echo "Oh My ZSH! We are done!"
