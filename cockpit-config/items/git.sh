# ~/.config/sketchybar/items/git.sh
# Bracket cluster: [ git · BRANCH · +N -M ]

sketchybar --add bracket git_box git_label git_value                  \
           --set git_box background.drawing=on                        \
                         background.color=$TRANSPARENT                \
                         background.border_color=$BRACKET_MAGIC       \
                         background.border_width=1                    \
                         background.height=30                         \
                         background.corner_radius=2

sketchybar --add item git_label right                                 \
           --set git_label icon=""                                   \
                           icon.font="$FONT_GLYPH:Regular:13.0"       \
                           icon.color=$MAGIC                          \
                           icon.padding_left=8                        \
                           icon.padding_right=4                       \
                           label="BRANCH"                             \
                           label.font="$FONT_MONO:Bold:8.0"           \
                           label.color=$MAGIC                         \
                           label.padding_left=0                       \
                           label.padding_right=8

sketchybar --add item git_value right                                 \
           --set git_value update_freq=10                             \
                           icon.drawing=off                           \
                           label.font="$FONT_MONO:Bold:11.0"          \
                           label.color=$FG                            \
                           label.padding_right=10                     \
                           script="$PLUGIN_DIR/git.sh"                \
           --subscribe git_value git_update front_app_switched
