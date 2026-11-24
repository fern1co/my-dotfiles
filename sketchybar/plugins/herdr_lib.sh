#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/herdr_lib.sh
# Helpers compartidos para la integración herdr ↔ sketchybar.
# sketchybar corre con un PATH mínimo: resolvemos binarios explícitamente.

export PATH="$HOME/.local/bin:/etc/profiles/per-user/$USER/bin:/run/current-system/sw/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

HERDR_BIN="${HERDR_BIN:-$(command -v herdr 2>/dev/null || echo "$HOME/.local/bin/herdr")}"

# Lista de agentes (JSON array) ordenada por prioridad: blocked > done > working > idle > unknown.
# Devuelve "[]" si el server de herdr no está corriendo.
herdr_agents() {
  local out
  out=$("$HERDR_BIN" agent list 2>/dev/null) || { echo "[]"; return 1; }
  echo "$out" | jq -c '
    (.result.agents // [])
    | map(. + {prio: ({blocked:0, done:1, working:2, idle:3, unknown:4}[.agent_status] // 9)})
    | sort_by(.prio, .workspace_id, .pane_id)
  ' 2>/dev/null || echo "[]"
}

# Enfoca un pane de herdr (también lo marca como "visto" → done desaparece).
herdr_focus_pane() {
  local pane="$1"
  [[ -z "$pane" ]] && return 1
  "$HERDR_BIN" agent focus "$pane" >/dev/null 2>&1
}

# Trae al frente la ventana de kitty que hospeda al cliente herdr.
herdr_raise_window() {
  local sock kitty_win_id
  # Socket de kitty: listen_on unix:/tmp/kitty → /tmp/kitty-<pid>
  for sock in /tmp/kitty-*; do
    [[ -S "$sock" ]] || continue
    kitty_win_id=$(kitty @ --to "unix:$sock" ls 2>/dev/null | jq -r '
      first(.[] | .tabs[] | .windows[]
        | select([.foreground_processes[]?.cmdline[0]?] | index("herdr"))
        | .id) // empty')
    if [[ -n "$kitty_win_id" ]]; then
      kitty @ --to "unix:$sock" focus-window --match "id:$kitty_win_id" >/dev/null 2>&1
      break
    fi
  done

  # Traer la ventana macOS al frente (cambia de space si hace falta).
  local yabai_win
  yabai_win=$(yabai -m query --windows 2>/dev/null | jq -r 'first(.[] | select(.app=="kitty") | .id) // empty')
  if [[ -n "$yabai_win" ]]; then
    yabai -m window --focus "$yabai_win" >/dev/null 2>&1
  else
    open -a kitty
  fi
}
