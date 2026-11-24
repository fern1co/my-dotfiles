#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/git.sh
# Branch + counts del repo cuyo path está en ~/.cache/git-current
# (escrito por alias `cdg` en tu shell — ver README)

source "$HOME/.config/sketchybar/colors.sh"

REPO_PATH=$(cat "$HOME/.cache/git-current" 2>/dev/null)

if [[ -z "$REPO_PATH" || ! -d "$REPO_PATH/.git" ]]; then
  for it in git_lb git_g git git_add git_del git_rb; do
    sketchybar --set $it drawing=off
  done
  exit 0
fi

cd "$REPO_PATH" || exit 0
BRANCH=$(git branch --show-current 2>/dev/null)
[[ -z "$BRANCH" ]] && BRANCH=$(git rev-parse --short HEAD 2>/dev/null)

# Truncate long branch names (max 20 chars + ellipsis)
MAX_LEN=20
if [[ ${#BRANCH} -gt $MAX_LEN ]]; then
  BRANCH="${BRANCH:0:$((MAX_LEN-1))}…"
fi

ADDED=$(git status --porcelain 2>/dev/null | grep -c '^.[MA?]')
DELETED=$(git status --porcelain 2>/dev/null | grep -c '^.D')
AHEAD=$(git rev-list --count '@{u}..HEAD' 2>/dev/null || echo 0)
BEHIND=$(git rev-list --count 'HEAD..@{u}' 2>/dev/null || echo 0)

# Show all wrappers
for it in git_lb git_g git git_rb; do
  sketchybar --set $it drawing=on
done

# Branch name (white)
sketchybar --set git label="$BRANCH"

# +N (added) — orange/warn
ADD_TOTAL=$((ADDED + AHEAD))
if [[ $ADD_TOTAL -gt 0 ]]; then
  sketchybar --set git_add drawing=on label="+$ADD_TOTAL"
else
  sketchybar --set git_add drawing=off
fi

# -N (deleted/behind) — red/crit
DEL_TOTAL=$((DELETED + BEHIND))
if [[ $DEL_TOTAL -gt 0 ]]; then
  sketchybar --set git_del drawing=on label="-$DEL_TOTAL"
else
  sketchybar --set git_del drawing=off
fi
