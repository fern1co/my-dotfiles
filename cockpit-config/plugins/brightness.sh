#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/brightness.sh
# Requiere `brightness` de homebrew: brew install brightness

source "$HOME/.config/sketchybar/colors.sh"

if command -v brightness &>/dev/null; then
  RAW=$(brightness -l 2>/dev/null | grep "display 0" | awk '{print $4}')
  PCT=$(awk "BEGIN { printf \"%.0f\", $RAW * 100 }")
else
  PCT="—"
fi

sketchybar --set brightness label="$PCT"
