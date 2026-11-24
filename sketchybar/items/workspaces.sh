# ~/.config/sketchybar/items/workspaces.sh
# Yabai spaces — V3 estilo HUD con underline glow

SPACES_JSON=$(yabai -m query --spaces 2>/dev/null)
SPACE_COUNT=$(echo "$SPACES_JSON" | grep -c '"index"')
[[ -z "$SPACE_COUNT" || "$SPACE_COUNT" -lt 1 ]] && SPACE_COUNT=7

for idx in $(seq 1 "$SPACE_COUNT"); do
  WS_LABEL=$(echo "$SPACES_JSON" | python3 -c "import json,sys; d=json.load(sys.stdin); print(next((s['label'] for s in d if s['index']==$idx), ''))" 2>/dev/null)
  [[ -z "$WS_LABEL" ]] && WS_LABEL="$idx"
  sketchybar --add space space.$idx left                                  \
             --set space.$idx space=$idx                                  \
                              label="$WS_LABEL"                           \
                              icon.drawing=off                            \
                              label.font="$FONT_MONO:Bold:11.0"           \
                              label.color=$DIM                            \
                              label.padding_left=10                       \
                              label.padding_right=10                      \
                              background.drawing=on                       \
                              background.height=44                        \
                              background.corner_radius=0                  \
                              background.color=$TRANSPARENT               \
                              background.border_color=$TRANSPARENT        \
                              background.border_width=0                   \
                              background.y_offset=-21                     \
                              click_script="yabai -m space --focus $idx"  \
                              script="$PLUGIN_DIR/spaces.sh"              \
             --subscribe space.$idx space_change
done

# Separador neon vertical después de los workspaces
sketchybar --add item ws_sep left                          \
           --set ws_sep label="│"                          \
                        label.font="$FONT_MONO:Thin:18.0"  \
                        label.color=$BRACKET_NEON          \
                        label.padding_left=8               \
                        label.padding_right=8              \
                        icon.drawing=off
