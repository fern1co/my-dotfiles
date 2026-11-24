#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/front_app.sh
# Muestra app en foco. Si es kitty, intenta extraer el path del CWD.

source "$HOME/.config/sketchybar/colors.sh"

APP_NAME="$INFO"
[[ -z "$APP_NAME" ]] && APP_NAME=$(osascript -e 'tell application "System Events" to get name of first application process whose frontmost is true' 2>/dev/null)

# Path corto si el front_app tiene un CWD cacheado (kitty alias `cdg`)
PATH_HINT=""
if [[ -f "$HOME/.cache/git-current" ]]; then
  PATH_HINT=$(cat "$HOME/.cache/git-current" | sed "s|$HOME|~|" | awk -F/ '{ if (NF<=4) print; else print "…/"$(NF-1)"/"$NF }')
fi

if [[ -n "$PATH_HINT" ]]; then
  LABEL="$APP_NAME · $PATH_HINT"
else
  LABEL="$APP_NAME"
fi

sketchybar --set front_app label="$LABEL"
