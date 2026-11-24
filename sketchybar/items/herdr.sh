# ~/.config/sketchybar/items/herdr.sh
# Cluster: [ herdr_lb glyph HERDR/estado dot herdr_rb ]
# Clic izq → agente más urgente en herdr · Clic der → popup con lista de agentes

sketchybar --add event herdr_update

# Bracket derecho neon (rightmost — added first on right)
sketchybar --add item herdr_rb right \
	--set herdr_rb icon="]" \
	icon.font="$FONT_MONO:Thin:32.0" \
	icon.color=$BRACKET_NEON \
	icon.padding_left=0 \
	icon.padding_right=4 \
	padding_left=-6 \
	label.drawing=off \
	click_script="$PLUGIN_DIR/herdr_click.sh"

# Dot de atención — color lo pone el plugin
sketchybar --add item herdr_dot right \
	--set herdr_dot icon.drawing=off \
	padding_left=0 \
	padding_right=0 \
	label="●" \
	label.font="$FONT_MONO:Bold:11.0" \
	label.color=$DIM \
	label.padding_left=2 \
	label.padding_right=0 \
	label.y_offset=-5 \
	click_script="$PLUGIN_DIR/herdr_click.sh"

# Column: HERDR (small) + estado (big)
sketchybar --add item herdr right \
	--set herdr update_freq=5 \
	padding_left=0 \
	padding_right=0 \
	icon="HERDR" \
	icon.font="$FONT_MONO:Bold:8.0" \
	icon.color=$TEAL \
	icon.padding_right=4 \
	icon.y_offset=7 \
	label.font="$FONT_MONO:Bold:11.0" \
	label.color=$FG \
	label.padding_left=-34 \
	label.padding_right=0 \
	label.y_offset=-5 \
	popup.align=right \
	popup.y_offset=6 \
	popup.background.color=$SURFACE \
	popup.background.corner_radius=10 \
	popup.background.border_width=1 \
	popup.background.border_color=$BRACKET_NEON \
	popup.blur_radius=10 \
	script="$PLUGIN_DIR/herdr.sh" \
	click_script="$PLUGIN_DIR/herdr_click.sh" \
	--subscribe herdr herdr_update system_woke

# Glyph
sketchybar --add item herdr_g right \
	--set herdr_g icon="$ICON_HERDR" \
	padding_left=0 \
	padding_right=5 \
	icon.font="$FONT_GLYPH:Regular:20.0" \
	icon.color=$TEAL \
	icon.padding_left=2 \
	icon.padding_right=0 \
	label.drawing=off \
	click_script="$PLUGIN_DIR/herdr_click.sh"

# Bracket izquierdo neon (leftmost in cluster — added last on right)
sketchybar --add item herdr_lb right \
	--set herdr_lb icon="[" \
	icon.font="$FONT_MONO:Thin:32.0" \
	icon.color=$BRACKET_NEON \
	icon.padding_left=6 \
	icon.padding_right=2 \
	padding_left=2 \
	label.drawing=off \
	click_script="$PLUGIN_DIR/herdr_click.sh"
