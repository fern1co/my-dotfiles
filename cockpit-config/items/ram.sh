# ~/.config/sketchybar/items/ram.sh
# Bracket cluster: [ ram · 10.1G ]

sketchybar --add bracket ram_box ram_label ram_value                  \
           --set ram_box background.drawing=on                        \
                         background.color=$TRANSPARENT                \
                         background.border_color=$BRACKET_MAGIC       \
                         background.border_width=1                    \
                         background.height=30                         \
                         background.corner_radius=2

sketchybar --add item ram_label right                                 \
           --set ram_label icon=""                                   \
                           icon.font="$FONT_GLYPH:Regular:13.0"       \
                           icon.color=$MAGIC                          \
                           icon.padding_left=8                        \
                           icon.padding_right=4                       \
                           label="RAM"                                \
                           label.font="$FONT_MONO:Bold:8.0"           \
                           label.color=$MAGIC                         \
                           label.padding_right=8

sketchybar --add item ram_value right                                 \
           --set ram_value update_freq=5                              \
                           icon.drawing=off                           \
                           label.font="$FONT_MONO:Bold:11.0"          \
                           label.color=$FG                            \
                           label.padding_right=10                     \
                           script="$PLUGIN_DIR/ram.sh"
