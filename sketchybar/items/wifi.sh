# ~/.config/sketchybar/items/wifi.sh
# Glyph + ssid (sin bracket — son items "ambiente" derecha)

# Separador neon antes del cluster ambiente
sketchybar --add item amb_sep right                       \
           --set amb_sep label="│"                        \
                         label.font="$FONT_MONO:Thin:18.0" \
                         label.color=$BRACKET_NEON         \
                         label.padding_left=6              \
                         label.padding_right=6             \
                         icon.drawing=off

sketchybar --add item wifi right                                      \
           --set wifi update_freq=10                                  \
                      icon.font="$FONT_GLYPH:Regular:14.0"            \
                      icon.color=$OK                                  \
                      icon.padding_left=4                             \
                      icon.padding_right=4                            \
                      label.font="$FONT_MONO:Medium:10.0"             \
                      label.color=$DIM                                \
                      label.padding_right=8                           \
                      script="$PLUGIN_DIR/wifi.sh"                    \
           --subscribe wifi wifi_change system_woke
