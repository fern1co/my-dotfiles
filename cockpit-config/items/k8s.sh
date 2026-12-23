# ~/.config/sketchybar/items/k8s.sh
# Bracket cluster: [ k8s · CTX · NS · ● ]

sketchybar --add bracket k8s_box k8s_label k8s_value                  \
           --set k8s_box background.drawing=on                        \
                         background.color=$TRANSPARENT                \
                         background.border_color=$BRACKET_ACCENT      \
                         background.border_width=1                    \
                         background.height=30                         \
                         background.corner_radius=2

sketchybar --add item k8s_label right                                 \
           --set k8s_label icon=""                                   \
                           icon.font="$FONT_GLYPH:Regular:13.0"       \
                           icon.color=$ACCENT                         \
                           icon.padding_left=8                        \
                           icon.padding_right=4                       \
                           label="CTX·NS"                             \
                           label.font="$FONT_MONO:Bold:8.0"           \
                           label.color=$ACCENT                        \
                           label.padding_right=8

sketchybar --add item k8s_value right                                 \
           --set k8s_value update_freq=15                             \
                           icon.drawing=off                           \
                           label.font="$FONT_MONO:Bold:11.0"          \
                           label.color=$FG                            \
                           label.padding_right=10                     \
                           script="$PLUGIN_DIR/k8s.sh"
