#!/usr/bin/env bash
# herdr-migrate-agents.sh — migra sesiones del Claude agents view a workspaces de herdr.
#
#   herdr-migrate-agents.sh inventory        # regenera el inventario desde `claude agents --json`
#   herdr-migrate-agents.sh stop-bg          # mata los procesos bg-spare que estén idle
#   herdr-migrate-agents.sh migrate a        # tier A: workspace + claude --resume corriendo
#   herdr-migrate-agents.sh migrate b        # tier B: workspace + comando pre-escrito (sin Enter)
#
# Idempotente: saltea sesiones cuyo label ya existe como workspace en herdr.
set -uo pipefail

INVENTORY="${HERDR_MIGRATE_INVENTORY:-$HOME/.local/share/herdr-migrate/inventory.tsv}"
mkdir -p "$(dirname "$INVENTORY")"

die() { printf 'error: %s\n' "$*" >&2; exit 1; }
[ "${HERDR_ENV:-}" = "1" ] || die "no estás dentro de un pane de herdr (HERDR_ENV != 1)"
command -v jq >/dev/null || die "falta jq"

slug() {  # herdr exige [a-z][a-z0-9_-]{0,31}
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' \
    | sed -e 's/^-*//' -e 's/-*$//' -e 's/^[^a-z]/a&/' | cut -c1-32
}

# sessionIds del tier A = los que tienen proceso bg vivo al momento de generar el inventario
live_sids() {
  for f in "$HOME"/.claude/sessions/*.json; do
    jq -r 'select(.kind=="bg") | .sessionId' "$f" 2>/dev/null
  done
}

cmd_inventory() {
  local live; live=$(live_sids | paste -sd, -)
  claude agents --json 2>/dev/null \
    | jq -r --arg live "$live" '
        ($live | split(",")) as $L
        | .[]
        | select(.state != null)            # descarta las interactivas (ya viven en herdr)
        | [ (if (.sessionId | IN($L[])) then "a" else "b" end), .sessionId, .cwd, .name ]
        | @tsv' > "$INVENTORY"
  printf 'inventario -> %s (%s filas: %s en tier A, %s en tier B)\n' \
    "$INVENTORY" "$(wc -l <"$INVENTORY" | tr -d ' ')" \
    "$(awk -F'\t' '$1=="a"' "$INVENTORY" | wc -l | tr -d ' ')" \
    "$(awk -F'\t' '$1=="b"' "$INVENTORY" | wc -l | tr -d ' ')"
}

cmd_stop_bg() {
  local pid status sid name
  for f in "$HOME"/.claude/sessions/*.json; do
    IFS=$'\t' read -r pid status sid name < <(
      jq -r 'select(.kind=="bg") | [.pid,.status,.sessionId,.name] | @tsv' "$f" 2>/dev/null)
    [ -n "${pid:-}" ] || continue
    if [ "$status" != "idle" ]; then
      printf 'SKIP  %-7s %s (status=%s) — esperá a que termine el turno\n' "$pid" "$name" "$status"
      continue
    fi
    kill "$pid" 2>/dev/null && printf 'KILL  %-7s %s\n' "$pid" "$name" \
                            || printf 'FAIL  %-7s %s\n' "$pid" "$name"
  done
  sleep 2
  printf 'bg-spare restantes: %s\n' "$(pgrep -f 'claude bg-spare' | wc -l | tr -d ' ')"
}

existing_labels() {
  herdr workspace list 2>/dev/null | jq -r '.result.workspaces[].label // empty'
}

cmd_migrate() {
  local tier="${1:-}"; [ "$tier" = a ] || [ "$tier" = b ] || die "uso: migrate <a|b>"
  [ -s "$INVENTORY" ] || die "inventario vacío; corré: $0 inventory"

  local have; have=$(existing_labels)
  local t sid cwd name ws pane json name32

  while IFS=$'\t' read -r t sid cwd name; do
    [ "$t" = "$tier" ] || continue
    name32=$(printf '%s' "$name" | cut -c1-40)

    if printf '%s\n' "$have" | grep -Fxq "$name32"; then
      printf 'SKIP  %s (workspace ya existe)\n' "$name32"; continue
    fi
    if [ ! -d "$cwd" ]; then
      printf 'SKIP  %s (cwd no existe: %s)\n' "$name32" "$cwd"; continue
    fi

    json=$(herdr workspace create --cwd "$cwd" --label "$name32" --no-focus 2>&1)
    ws=$(jq -r '.result.workspace.workspace_id // empty' <<<"$json" 2>/dev/null)
    pane=$(jq -r '.result.root_pane.pane_id // empty' <<<"$json" 2>/dev/null)
    if [ -z "$ws" ] || [ -z "$pane" ]; then
      printf 'FAIL  %s — workspace create: %s\n' "$name32" "$json"; continue
    fi

    if [ "$tier" = a ]; then
      if out=$(herdr agent start "$(slug "$name")" --kind claude --pane "$pane" -- --resume "$sid" 2>&1); then
        printf 'OK    %-6s %-40s agente arrancado (%s)\n' "$ws" "$name32" "${sid:0:8}"
      else
        # agent_not_ready = arrancó pero está bloqueado; el pane igual queda usable
        printf 'WARN  %-6s %-40s %s\n' "$ws" "$name32" "$(jq -rc '.error.code // .' <<<"$out" 2>/dev/null || printf '%s' "$out")"
      fi
    else
      herdr pane send-text "$pane" "claude --resume $sid" >/dev/null 2>&1 \
        && printf 'OK    %-6s %-40s comando pre-escrito (%s)\n' "$ws" "$name32" "${sid:0:8}" \
        || printf 'WARN  %-6s %-40s send-text falló\n' "$ws" "$name32"
    fi
  done < "$INVENTORY"
}

case "${1:-}" in
  inventory) cmd_inventory ;;
  stop-bg)   cmd_stop_bg ;;
  migrate)   shift; cmd_migrate "$@" ;;
  *) die "uso: $0 {inventory|stop-bg|migrate <a|b>}" ;;
esac
