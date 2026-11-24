#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/cpu.sh

source "$HOME/.config/sketchybar/colors.sh"

CORE_COUNT=$(sysctl -n hw.logicalcpu)
CPU_INFO=$(top -l 2 -n 0 -s 1 | grep -E "^CPU" | tail -n 1)
CPU_USER=$(echo "$CPU_INFO" | awk '{print $3}' | sed 's/%//')
CPU_SYS=$(echo "$CPU_INFO" | awk '{print $5}' | sed 's/%//')
CPU_TOTAL=$(awk "BEGIN { printf \"%.0f\", $CPU_USER + $CPU_SYS }")

if [[ $CPU_TOTAL -gt 80 ]]; then
  COLOR=$CRIT
elif [[ $CPU_TOTAL -gt 50 ]]; then
  COLOR=$WARN
else
  COLOR=$FG
fi

sketchybar --set cpu label="${CPU_TOTAL}%" label.color=$COLOR
sketchybar --push cpu_graph "$(awk "BEGIN { printf \"%.3f\", $CPU_TOTAL/100 }")"
