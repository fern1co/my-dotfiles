#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/claude.sh
# % consumido del bloque activo de 5h vs límite detectado.
# Cache 5min en /tmp para evitar npx slowness en cada tick.

source "$HOME/.config/sketchybar/colors.sh"

CACHE="/tmp/sketchybar-ccusage.json"
TTL=300  # 5 min

# Refrescar cache si no existe o es viejo
if [[ ! -f "$CACHE" ]] || [[ $(($(date +%s) - $(stat -f %m "$CACHE" 2>/dev/null || echo 0))) -gt $TTL ]]; then
  perl -e 'alarm 30; exec @ARGV' npx -y ccusage blocks --active --token-limit max --json 2>/dev/null > "$CACHE.tmp" \
    && mv "$CACHE.tmp" "$CACHE" \
    || rm -f "$CACHE.tmp"
fi

if [[ ! -s "$CACHE" ]]; then
  sketchybar --set claude label="—" label.color=$DIM
  exit 0
fi

BLOCK=$(jq -r '.blocks[0] // empty' "$CACHE")
if [[ -z "$BLOCK" ]]; then
  sketchybar --set claude label="0% · 0" label.color=$DIM
  exit 0
fi

TOKENS=$(echo "$BLOCK" | jq -r '.totalTokens // 0')
LIMIT=$(echo "$BLOCK" | jq -r '.tokenLimitStatus.limit // 0')

if [[ "$LIMIT" -le 0 ]]; then
  PCT=0
else
  PCT=$(awk "BEGIN { printf \"%.1f\", ($TOKENS/$LIMIT)*100 }")
fi

if [[ $TOKENS -ge 1000000 ]]; then
  TOKENS_FMT=$(awk "BEGIN { printf \"%.1fM\", $TOKENS/1000000 }")
elif [[ $TOKENS -ge 1000 ]]; then
  TOKENS_FMT=$(awk "BEGIN { printf \"%.1fk\", $TOKENS/1000 }")
else
  TOKENS_FMT="$TOKENS"
fi

PCT_INT=${PCT%.*}
if [[ $PCT_INT -gt 80 ]]; then
  COLOR=$CRIT
elif [[ $PCT_INT -gt 60 ]]; then
  COLOR=$WARN
else
  COLOR=$FG
fi

sketchybar --set claude label="${PCT}% · ${TOKENS_FMT}" label.color=$COLOR

GRAPH_VAL=$(awk "BEGIN { v=$PCT/100; if (v>1) v=1; printf \"%.3f\", v }")
sketchybar --push claude_graph "$GRAPH_VAL"
