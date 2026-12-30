#!/bin/sh

DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)" || exit 1

if [ "$(uname)" = "Darwin" ]; then
  if ! command -v brew > /dev/null 2>&1; then
    if [ ! -x /opt/homebrew/bin/brew ] && [ ! -x /usr/local/bin/brew ]; then
      echo 'Installing Homebrew...'
      brew_installer="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/master/install.sh)" || exit 1
      /bin/bash -c "$brew_installer" || exit 1
    fi
    if [ -x /opt/homebrew/bin/brew ]; then
      export PATH="/opt/homebrew/bin:$PATH"
    elif [ -x /usr/local/bin/brew ]; then
      export PATH="/usr/local/bin:$PATH"
    else
      echo 'Homebrew was not found on PATH or in a standard install location.' >&2
      exit 1
    fi
  fi

  echo 'Any packages today...?'
  if ! brew bundle check --file "$DIR/Brewfile"; then
    echo 'Bundling them up for you now...'
    brew bundle install --file "$DIR/Brewfile" || exit 1
  fi
fi

if [ -n "$CODESPACES" ]; then
  echo 'Installing some packages into the Codespace...'

  sudo apt update
  sudo apt-get install -y fzf \
    tmux \
    universal-ctags \
    ripgrep \
    libfuse2 \
    xsel \
    bat

  # starship isn't in Ubuntu 20.04's apt repositories
  if ! command -v starship > /dev/null 2>&1; then
    curl -sS https://starship.rs/install.sh | sh -s -- -y
  fi

  # Rex server, so this codespace can be added as a Rex remote host
  # (ssh://<codespace-name>.codespace).
  if ! command -v rex > /dev/null 2>&1; then
    echo 'Installing Rex server...'
    curl -fsSL https://pkgs.superlogical.com/rex/install.sh | sh
  fi

  # Codespaces have no systemd, so nothing restarts the Rex server after the
  # codespace stops and resumes. ~/.zshenv runs for every SSH command,
  # including the Rex app's connection, so start the server there if needed.
  if ! grep -q 'rex-autostart' "$HOME/.zshenv" 2> /dev/null; then
    cat >> "$HOME/.zshenv" << 'EOF'

# rex-autostart (dotfiles): restart the Rex server after a codespace resumes
if [[ -n "$CODESPACES" ]] && (( $+commands[rex] )) && ! pgrep -u $UID -x rex > /dev/null 2>&1; then
  rex server start > /dev/null 2>&1
fi
EOF
  fi

  # Install neovim
  #NVIM_VERSION=0.8.1
  #curl -L -o $HOME/bin/nvim --create-dirs https://github.com/neovim/neovim/releases/download/v${NVIM_VERSION}/nvim.appimage
  #chmod a+x $HOME/bin/nvim

  curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim.appimage
  chmod u+x nvim.appimage
  ./nvim.appimage --appimage-extract
  ./squashfs-root/AppRun --version
  sudo mv squashfs-root /
  sudo ln -s /squashfs-root/AppRun /usr/bin/nvim

  # Vim Plug
  # sh -c 'curl -fLo "${XDG_DATA_HOME:-$HOME/.local/share}"/nvim/site/autoload/plug.vim --create-dirs \
  #     https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'

  # Install ruby-lsp
  # Only run this inside a dotcom codespace
  if [ -d "/workspaces/github" ]; then
    export RAILS_ROOT="/workspaces/github"
    export PATH=$RAILS_ROOT/vendor/ruby/"$(/workspaces/github/config/ruby-version)"/bin:$PATH
    gem install ruby-lsp
    gem install rainbow regexp_parser unicode-display_width rubocop-ast ruby-progressbar lint_roller parallel
  fi
fi

# Link all linkable files
for linkable in "$DIR"/*/*.symlink; do
  [ -f "$linkable" ] || continue
  name=${linkable##*/}
  target="$HOME/.${name%.symlink}"
  if [ -L "$target" ]; then
    continue
  elif [ -e "$target" ]; then
    printf 'Skipping existing %s\n' "$target"
  else
    echo "🔗 Linking $target → $linkable."
    ln -s "$linkable" "$target" || exit 1
  fi
done

for executable in "$DIR"/*/install.sh; do
  [ -f "$executable" ] || continue
  echo "👟 Running $executable."
  sh "$executable" || exit "$?"
done
