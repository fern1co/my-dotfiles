# ~/.config/sketchybar/items/battery.sh

sketchybar --add item battery right                                   \
           --set battery update_freq=30                               \
                         icon.font="$FONT_GLYPH:Regular:15.0"         \
                         icon.padding_left=4                          \
                         icon.padding_right=4                         \
                         label.font="$FONT_MONO:Bold:11.5"            \
                         label.padding_right=8                        \
                         script="$PLUGIN_DIR/battery.sh"              \
           --subscribe battery system_woke power_source_change
