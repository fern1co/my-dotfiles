# ~/.config/sketchybar/items/cpu.sh
# Bracket cluster: [ cpu · 11% ]

sketchybar --add bracket cpu_box cpu_label cpu_value                  \
           --set cpu_box background.drawing=on                        \
                         background.color=$TRANSPARENT                \
                         background.border_color=$BRACKET_ACCENT      \
                         background.border_width=1                    \
                         background.height=30                         \
                         background.corner_radius=2

sketchybar --add item cpu_label right                                 \
           --set cpu_label icon=""                                   \
                           icon.font="$FONT_GLYPH:Regular:13.0"       \
                           icon.color=$ACCENT                         \
                           icon.padding_left=8                        \
                           icon.padding_right=4                       \
                           label="CPU"                                \
                           label.font="$FONT_MONO:Bold:8.0"           \
                           label.color=$ACCENT                        \
                           label.padding_right=8

sketchybar --add item cpu_value right                                 \
           --set cpu_value update_freq=2                              \
                           icon.drawing=off                           \
                           label.font="$FONT_MONO:Bold:11.0"          \
                           label.color=$FG                            \
                           label.padding_right=10                     \
                           script="$PLUGIN_DIR/cpu.sh"
