#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/ram.sh

source "$HOME/.config/sketchybar/colors.sh"

PAGE_SIZE=$(sysctl -n hw.pagesize)
TOTAL_BYTES=$(sysctl -n hw.memsize)
TOTAL_GB=$(awk "BEGIN { printf \"%.1f\", $TOTAL_BYTES/1073741824 }")

VM_STAT=$(vm_stat)
PAGES_ACTIVE=$(echo "$VM_STAT" | awk '/Pages active/ {gsub(/\./,"",$3); print $3}')
PAGES_WIRED=$(echo "$VM_STAT" | awk '/Pages wired down/ {gsub(/\./,"",$4); print $4}')
PAGES_COMP=$(echo "$VM_STAT" | awk '/Pages occupied by compressor/ {gsub(/\./,"",$5); print $5}')

USED_BYTES=$(( (PAGES_ACTIVE + PAGES_WIRED + PAGES_COMP) * PAGE_SIZE ))
USED_GB=$(awk "BEGIN { printf \"%.1f\", $USED_BYTES/1073741824 }")

PCT=$(awk "BEGIN { printf \"%.0f\", ($USED_BYTES/$TOTAL_BYTES)*100 }")

if [[ $PCT -gt 85 ]]; then
  COLOR=$CRIT
elif [[ $PCT -gt 70 ]]; then
  COLOR=$WARN
else
  COLOR=$FG
fi

sketchybar --set ram label="${USED_GB}G" label.color=$COLOR
sketchybar --push ram_graph "$(awk "BEGIN { printf \"%.3f\", $PCT/100 }")"
