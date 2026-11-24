# ~/.config/sketchybar/items/ram.sh
# Cluster: [ ram_lb glyph LABEL/value graph ram_rb ]

# Bracket derecho neon (rightmost — added first on right)
sketchybar --add item ram_rb right \
	--set ram_rb icon="]" \
	padding_left=0 \
	icon.font="$FONT_MONO:Thin:32.0" \
	icon.color=$BRACKET_NEON \
	icon.padding_left=0 \
	icon.padding_right=4 \
	padding_left=-10 \
	label.drawing=off

# Graph (sparkline)
sketchybar --add graph ram_graph right 32 \
	--set ram_graph graph.color=$MAGIC \
	graph.fill_color=0x40bb9af7 \
	graph.line_width=1.0 \
	background.height=24 \
	background.color=$TRANSPARENT \
	padding_left=0 \
	padding_right=0 \
	padding_left=-10

# Column: LABEL (small) + value (big)
sketchybar --add item ram right \
	--set ram update_freq=5 \
	padding_left=0 \
	padding_right=0 \
	icon="RAM" \
	icon.font="$FONT_MONO:Bold:8.0" \
	icon.color=$MAGIC \
	icon.padding_right=4 \
	icon.y_offset=7 \
	label.font="$FONT_MONO:Bold:11.0" \
	label.color=$FG \
	label.padding_left=-23 \
	label.padding_right=0 \
	label.y_offset=-5 \
	script="$PLUGIN_DIR/ram.sh"

# Glyph
sketchybar --add item ram_g right \
	--set ram_g icon="$ICON_RAM" \
	padding_left=0 \
	padding_right=5 \
	icon.font="$FONT_GLYPH:Regular:20.0" \
	icon.color=$MAGIC \
	icon.padding_left=2 \
	icon.padding_right=0 \
	label.drawing=off

# Bracket izquierdo neon (leftmost in cluster — added last on right)
sketchybar --add item ram_lb right \
	--set ram_lb icon="[" \
	icon.font="$FONT_MONO:Thin:32.0" \
	icon.color=$BRACKET_NEON \
	icon.padding_left=6 \
	icon.padding_right=2 \
	padding_left=2 \
	label.drawing=off
