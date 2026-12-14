#!/bin/sh

DIR="$(pwd -P $0)"
OS="$(uname)"

if [ "$OS" = "Darwin" ]; then
  if ! command -v brew &> /dev/null; then
    echo 'Installing Homebrew...'
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/master/install.sh)"
  fi

  echo 'Any packages today...?'
  if ! brew bundle check; then
    echo 'Bundling them up for you now...'
    brew bundle install
    
    echo 'FZF install useful key bindings and fuzzy completion'
    $(brew --prefix)/opt/fzf/install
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
for linkable in $DIR/**/*.symlink; do
  target=$HOME"/."$(basename $linkable | sed 's/.symlink//')
  if [ ! -L $target ]; then
    echo "🔗 Linking $target → $linkable."
    ln -Ff -s $linkable $target
  fi
done

for executable in $DIR/**/install.sh; do
  echo "👟 Running $executable."
  sh $executable
done
