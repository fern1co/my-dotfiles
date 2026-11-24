#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/herdr.sh
# Estado de agentes en herdr: cuántos están bloqueados (esperan aprobación/input),
# terminados sin revisar, trabajando o idle. Rellena el popup con la lista.

source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/plugins/herdr_lib.sh"

AGENTS=$(herdr_agents)

if [[ "$AGENTS" == "[]" ]]; then
  sketchybar --set herdr label="—" label.color=$DIM \
             --set herdr_dot label.color=$DIM \
             --set herdr_g icon.color=$DIM
  sketchybar --remove '/herdr\.agent\..*/' 2>/dev/null
  exit 0
fi

count() { echo "$AGENTS" | jq -r --arg s "$1" '[.[] | select(.agent_status==$s)] | length'; }
BLOCKED=$(count blocked)
DONE=$(count done)
WORKING=$(count working)
IDLE=$(count idle)
TOTAL=$(echo "$AGENTS" | jq -r 'length')

# Label: sólo lo relevante, prioridad a lo que pide atención
PARTS=()
[[ $BLOCKED -gt 0 ]] && PARTS+=("${BLOCKED} blk")
[[ $DONE -gt 0 ]]    && PARTS+=("${DONE} done")
[[ $WORKING -gt 0 ]] && PARTS+=("${WORKING} run")
[[ ${#PARTS[@]} -eq 0 ]] && PARTS+=("${IDLE} idle")
LABEL=$(printf '%s · ' "${PARTS[@]}"); LABEL=${LABEL% · }

if [[ $BLOCKED -gt 0 ]]; then
  COLOR=$CRIT
elif [[ $DONE -gt 0 ]]; then
  COLOR=$WARN
elif [[ $WORKING -gt 0 ]]; then
  COLOR=$TEAL
else
  COLOR=$DIM
fi

sketchybar --set herdr label="$LABEL" label.color=$FG \
           --set herdr_dot label.color=$COLOR \
           --set herdr_g icon.color=$([[ $BLOCKED -gt 0 || $DONE -gt 0 ]] && echo $COLOR || echo $TEAL)

# ── Popup: un ítem por agente (blocked/done primero), clic → foco en ese pane ──
# Sólo reconstruir si cambió la lista, para no parpadear con el popup abierto.
SIG=$(echo "$AGENTS" | jq -c '[.[] | [.pane_id, .agent_status, .terminal_title_stripped]]' | md5 -q)
SIG_FILE="/tmp/sketchybar-herdr.sig"
if [[ -f "$SIG_FILE" && "$(cat "$SIG_FILE")" == "$SIG" ]]; then
  exit 0
fi
echo "$SIG" > "$SIG_FILE"

sketchybar --remove '/herdr\.agent\..*/' 2>/dev/null

i=0
while IFS=$'\t' read -r PANE STATUS WS TITLE; do
  case "$STATUS" in
    blocked) ICON="⏸"; C=$CRIT ;;
    done)    ICON="✓"; C=$WARN ;;
    working) ICON="▶"; C=$TEAL ;;
    idle)    ICON="·"; C=$DIM ;;
    *)       ICON="?"; C=$DIM ;;
  esac
  TITLE=${TITLE:-"(sin título)"}
  TITLE=$(echo "$TITLE" | cut -c1-48)
  sketchybar --add item "herdr.agent.$i" popup.herdr \
    --set "herdr.agent.$i" \
      icon="$ICON" \
      icon.font="$FONT_MONO:Bold:11.0" \
      icon.color=$C \
      icon.padding_left=8 \
      icon.padding_right=6 \
      label="$TITLE  ${WS}" \
      label.font="$FONT_MONO:Regular:11.0" \
      label.color=$([[ "$STATUS" == "idle" ]] && echo $MUTED || echo $FG) \
      label.padding_right=10 \
      background.drawing=off \
      click_script="$HOME/.config/sketchybar/plugins/herdr_click.sh focus '$PANE'"
  i=$((i+1))
done < <(echo "$AGENTS" | jq -r '.[] | [.pane_id, .agent_status, .workspace_id, (.terminal_title_stripped // .name // "")] | @tsv' | head -20)
