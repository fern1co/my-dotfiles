#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/disk.sh

source "$HOME/.config/sketchybar/colors.sh"

DF_OUT=$(df -h / | tail -n 1)
FREE=$(echo "$DF_OUT" | awk '{print $4}')
USED_PCT=$(echo "$DF_OUT" | awk '{print $5}' | sed 's/%//')

if [[ $USED_PCT -gt 90 ]]; then
  COLOR=$CRIT
elif [[ $USED_PCT -gt 80 ]]; then
  COLOR=$WARN
else
  COLOR=$FG
fi

sketchybar --set disk label="${FREE} free" label.color=$COLOR
sketchybar --push disk_graph "$(awk "BEGIN { printf \"%.3f\", $USED_PCT/100 }")"
