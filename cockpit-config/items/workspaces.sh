# ~/.config/sketchybar/items/workspaces.sh
# Aerospace workspaces — V3 estilo HUD con underline glow

WORKSPACES=("TERM" "WEB" "KBS" "MSG" "$" "⊕")

for ws in "${WORKSPACES[@]}"; do
  sketchybar --add item space.$ws left                                    \
             --set space.$ws label="$ws"                                  \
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
                              click_script="aerospace workspace $ws"      \
                              script="$PLUGIN_DIR/aerospace.sh $ws"       \
             --subscribe space.$ws aerospace_workspace_change
done

# Separador neon vertical después de los workspaces
sketchybar --add item ws_sep left                          \
           --set ws_sep label="│"                          \
                        label.font="$FONT_MONO:Thin:18.0"  \
                        label.color=$BRACKET_NEON          \
                        label.padding_left=8               \
                        label.padding_right=8              \
                        icon.drawing=off
