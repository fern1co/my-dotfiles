# ~/.config/sketchybar/items/brightness.sh

sketchybar --add item brightness right                                \
           --set brightness update_freq=5                             \
                            icon="$ICON_BRIGHT"                       \
                            icon.font="$FONT_GLYPH:Regular:14.0"      \
                            icon.color=$WARN                          \
                            icon.padding_left=4                       \
                            icon.padding_right=4                      \
                            label.font="$FONT_MONO:Bold:10.0"         \
                            label.color=$FG                           \
                            label.padding_right=8                     \
                            script="$PLUGIN_DIR/brightness.sh"        \
           --subscribe brightness brightness_change
