#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/claude.sh
# Lee usage diario desde un JSON. Ajusta USAGE_FILE al path real
# (puede ser un cache que tu MCP escribe, o un cron que llama a la API).

source "$HOME/.config/sketchybar/colors.sh"

USAGE_FILE="$HOME/.claude/usage.json"

if [[ ! -f "$USAGE_FILE" ]]; then
  sketchybar --set claude_value label="—" label.color=$DIM
  exit 0
fi

PCT=$(jq -r '.daily.percent_used // 0' "$USAGE_FILE")
TOKENS=$(jq -r '.daily.tokens_used // 0' "$USAGE_FILE")

# Format tokens
if [[ $TOKENS -ge 1000000 ]]; then
  TOKENS_FMT=$(awk "BEGIN { printf \"%.1fM\", $TOKENS/1000000 }")
elif [[ $TOKENS -ge 1000 ]]; then
  TOKENS_FMT=$(awk "BEGIN { printf \"%.1fk\", $TOKENS/1000 }")
else
  TOKENS_FMT="$TOKENS"
fi

# Color por umbral
PCT_INT=${PCT%.*}
if [[ $PCT_INT -gt 80 ]]; then
  COLOR=$CRIT
elif [[ $PCT_INT -gt 60 ]]; then
  COLOR=$WARN
else
  COLOR=$FG
fi

sketchybar --set claude_value label="${PCT}% · ${TOKENS_FMT}" label.color=$COLOR
