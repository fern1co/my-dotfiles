# ~/.config/sketchybar/items/disk.sh
# Bracket cluster: [ disk · 1.2T free ]

sketchybar --add bracket disk_box disk_label disk_value               \
           --set disk_box background.drawing=on                       \
                          background.color=$TRANSPARENT               \
                          background.border_color=$BRACKET_FAINT      \
                          background.border_width=1                   \
                          background.height=30                        \
                          background.corner_radius=2

sketchybar --add item disk_label right                                \
           --set disk_label icon=""                                  \
                            icon.font="$FONT_GLYPH:Regular:13.0"      \
                            icon.color=$MUTED                         \
                            icon.padding_left=8                       \
                            icon.padding_right=4                      \
                            label="DISK"                              \
                            label.font="$FONT_MONO:Bold:8.0"          \
                            label.color=$DIM                          \
                            label.padding_right=8

sketchybar --add item disk_value right                                \
           --set disk_value update_freq=60                            \
                            icon.drawing=off                          \
                            label.font="$FONT_MONO:Bold:11.0"         \
                            label.color=$FG                           \
                            label.padding_right=10                    \
                            script="$PLUGIN_DIR/disk.sh"
