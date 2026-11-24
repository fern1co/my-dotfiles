#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/spaces.sh
# Resalta el space yabai activo con underline glow + label en NEON.
# sketchybar inyecta SELECTED=true|false para items tipo `space`.

source "$HOME/.config/sketchybar/colors.sh"

if [[ "$SELECTED" == "true" ]]; then
  sketchybar --set "$NAME"                                          \
    label.color=$NEON                                               \
    label.font="JetBrains Mono:Heavy:14.0"                          \
    background.drawing=on                                           \
    background.color=$NEON                                          \
    background.border_color=$NEON                                   \
    background.border_width=0                                       \
    background.height=3                                             \
    background.y_offset=-18                                         \
    background.corner_radius=2
else
  sketchybar --set "$NAME"                                          \
    label.color=$DIM                                                \
    label.font="JetBrains Mono:Bold:11.0"                           \
    background.drawing=off
fi
