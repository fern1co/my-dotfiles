#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/git.sh
# Branch + dirty del repo cuyo path está en ~/.cache/git-current
# (escrito por alias `cdg` en tu shell — ver README)

source "$HOME/.config/sketchybar/colors.sh"

REPO_PATH=$(cat "$HOME/.cache/git-current" 2>/dev/null)

if [[ -z "$REPO_PATH" || ! -d "$REPO_PATH/.git" ]]; then
  sketchybar --set git_box drawing=off
  sketchybar --set git_label drawing=off
  sketchybar --set git_value drawing=off
  exit 0
fi

cd "$REPO_PATH" || exit 0
BRANCH=$(git branch --show-current 2>/dev/null)
[[ -z "$BRANCH" ]] && BRANCH=$(git rev-parse --short HEAD 2>/dev/null)

ADDED=$(git status --porcelain 2>/dev/null | grep -c '^.[MA?]')
DELETED=$(git status --porcelain 2>/dev/null | grep -c '^.D')
AHEAD=$(git rev-list --count '@{u}..HEAD' 2>/dev/null || echo 0)
BEHIND=$(git rev-list --count 'HEAD..@{u}' 2>/dev/null || echo 0)

LABEL="$BRANCH"
[[ "$ADDED" -gt 0 ]] && LABEL="$LABEL +$ADDED"
[[ "$DELETED" -gt 0 ]] && LABEL="$LABEL -$DELETED"
[[ "$AHEAD" -gt 0 ]] && LABEL="$LABEL ↑$AHEAD"
[[ "$BEHIND" -gt 0 ]] && LABEL="$LABEL ↓$BEHIND"

sketchybar --set git_box drawing=on
sketchybar --set git_label drawing=on
sketchybar --set git_value drawing=on label="$LABEL"
