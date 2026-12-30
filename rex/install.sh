#!/bin/sh

DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)" || exit 1
REX_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/rex"
TARGET="$REX_DIR/init.lua"
THEME="Catppuccin Macchiato"
GHOSTTY_THEME="/Applications/Ghostty.app/Contents/Resources/ghostty/themes/$THEME"

echo "Setting up Rex."

mkdir -p "$REX_DIR" || exit 1
if [ "$(readlink "$TARGET" 2> /dev/null)" != "$DIR/init.lua" ]; then
  if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
    backup="$TARGET.backup.$(date +%Y%m%d%H%M%S)"
    echo "Backing up existing $TARGET to $backup"
    mv "$TARGET" "$backup" || exit 1
  fi
  echo "🔗 Linking $TARGET → $DIR/init.lua."
  ln -s "$DIR/init.lua" "$TARGET" || exit 1
fi

if ! command -v rex > /dev/null 2>&1; then
  echo "Rex CLI not found; the config will load the next time Rex starts."
  exit 0
fi

rex --autostart=false config reload > /dev/null 2>&1 \
  && echo "Reloaded Rex config." \
  || echo "Rex server not running; the config will load the next time Rex starts."

# The theme lives in Rex.app's preferences, so it can only be imported through
# a running app with Settings → General → Remote Control turned on.
[ "$(uname)" = "Darwin" ] || exit 0
theme_installed() {
  defaults export com.superlogical.rex - 2> /dev/null \
    | awk '/<key>Workspace.customThemes<\/key>/{f=1;next} f&&/<data>/{d=1;sub(/.*<data>/,"")} d&&/<\/data>/{sub(/<\/data>.*/,"");print;exit} d{print}' \
    | tr -d ' \t\n' | base64 -D 2> /dev/null | grep -q "\"name\":\"$THEME\""
}
if theme_installed; then
  echo "Rex theme $THEME already installed."
elif [ ! -f "$GHOSTTY_THEME" ]; then
  echo "Ghostty's $THEME theme not found; import it in Rex with Change Theme… later."
elif rex --autostart=false do client.theme.import "path=$GHOSTTY_THEME" > /dev/null 2>&1; then
  echo "🎨 Imported $THEME into Rex."
else
  echo "Couldn't import the Rex theme. Open Rex, turn on Settings → General → Remote Control, and rerun $0."
fi
