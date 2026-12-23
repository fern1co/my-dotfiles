# ~/.config/sketchybar/items/front_app.sh
# App activa (junto a workspaces, reemplaza la barra inferior)

sketchybar --add item front_app left                              \
           --set front_app icon.drawing=off                       \
                           label.font="$FONT_MONO:Bold:10.5"      \
                           label.color=$FG                        \
                           label.padding_left=4                   \
                           label.padding_right=10                 \
                           script="$PLUGIN_DIR/front_app.sh"      \
           --subscribe front_app front_app_switched
