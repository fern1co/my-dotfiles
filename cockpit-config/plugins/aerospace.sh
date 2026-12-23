#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/aerospace.sh
# Resalta el workspace activo con underline glow + label en NEON

source "$HOME/.config/sketchybar/colors.sh"

WS_ID="$1"

if [[ "$WS_ID" == "$FOCUSED_WORKSPACE" ]]; then
  sketchybar --set "space.$WS_ID"                                  \
    label.color=$NEON                                              \
    label.font="JetBrains Mono:Heavy:11.0"                         \
    background.drawing=on                                          \
    background.color=$WS_BG_ACTIVE                                 \
    background.border_color=$NEON                                  \
    background.border_width=0                                      \
    background.height=2                                            \
    background.y_offset=-21                                        \
    background.corner_radius=0
else
  sketchybar --set "space.$WS_ID"                                  \
    label.color=$DIM                                               \
    label.font="JetBrains Mono:Bold:11.0"                          \
    background.drawing=off
fi
