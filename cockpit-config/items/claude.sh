# ~/.config/sketchybar/items/claude.sh
# Bracket cluster: [ claude · 62% · 2.4M ]

sketchybar --add bracket claude_box claude_label claude_value         \
           --set claude_box background.drawing=on                     \
                            background.color=$TRANSPARENT             \
                            background.border_color=$BRACKET_ORANGE   \
                            background.border_width=1                 \
                            background.height=30                      \
                            background.corner_radius=2

sketchybar --add item claude_label right                              \
           --set claude_label icon=""                                \
                              icon.font="$FONT_GLYPH:Regular:13.0"    \
                              icon.color=$ORANGE                      \
                              icon.padding_left=8                     \
                              icon.padding_right=4                    \
                              label="CLAUDE"                          \
                              label.font="$FONT_MONO:Bold:8.0"        \
                              label.color=$ORANGE                     \
                              label.padding_right=8

sketchybar --add item claude_value right                              \
           --set claude_value update_freq=60                          \
                              icon.drawing=off                        \
                              label.font="$FONT_MONO:Bold:11.0"       \
                              label.color=$FG                         \
                              label.padding_right=10                  \
                              script="$PLUGIN_DIR/claude.sh"
