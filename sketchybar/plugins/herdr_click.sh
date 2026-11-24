#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/herdr_click.sh
# Clic izquierdo  → ir al agente más urgente (blocked > done) en herdr y traer kitty al frente.
# Clic derecho    → toggle popup con la lista de agentes.
# "focus <pane>"  → (desde el popup) ir a ese agente concreto.

source "$HOME/.config/sketchybar/plugins/herdr_lib.sh"

ACTION="${1:-}"

if [[ "$ACTION" == "focus" ]]; then
  herdr_focus_pane "$2"
  herdr_raise_window
  sketchybar --set herdr popup.drawing=off
  sketchybar --trigger herdr_update
  exit 0
fi

if [[ "${BUTTON:-left}" == "right" ]]; then
  sketchybar --set herdr popup.drawing=toggle
  exit 0
fi

# Clic izquierdo: el primero en la lista ya viene ordenado por prioridad.
PANE=$(herdr_agents | jq -r 'first(.[] | select(.agent_status=="blocked" or .agent_status=="done") | .pane_id) // empty')
[[ -n "$PANE" ]] && herdr_focus_pane "$PANE"
herdr_raise_window
sketchybar --set herdr popup.drawing=off
sketchybar --trigger herdr_update
