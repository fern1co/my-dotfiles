# ~/.config/sketchybar/items/cpu.sh
# Cluster: [ cpu_lb glyph LABEL/value graph cpu_rb ]

# Bracket derecho neon (rightmost — added first on right)
sketchybar --add item cpu_rb right \
	--set cpu_rb icon="]" \
	padding_left=0 \
	icon.font="$FONT_MONO:Thin:32.0" \
	icon.color=$BRACKET_NEON \
	icon.padding_left=0 \
	icon.padding_right=4 \
	padding_left=-10 \
	label.drawing=off

# Graph (sparkline) — 30px wide
sketchybar --add graph cpu_graph right 32 \
	--set cpu_graph graph.color=$ACCENT \
	graph.fill_color=0x407aa2f7 \
	graph.line_width=1.0 \
	background.height=24 \
	background.color=$TRANSPARENT \
	padding_left=0 \
	padding_right=0 \
	padding_left=-10

# Column: LABEL (small) + value (big)
sketchybar --add item cpu right \
	--set cpu update_freq=2 \
	padding_left=0 \
	padding_right=0 \
	icon="CPU" \
	icon.font="$FONT_MONO:Bold:8.0" \
	icon.color=$ACCENT \
	icon.padding_right=4 \
	icon.y_offset=7 \
	label.font="$FONT_MONO:Bold:11.0" \
	label.color=$FG \
	label.padding_left=-23 \
	label.padding_right=0 \
	label.y_offset=-5 \
	script="$PLUGIN_DIR/cpu.sh"

# Glyph
sketchybar --add item cpu_g right \
	--set cpu_g icon="$ICON_CPU" \
	padding_left=0 \
	padding_right=5 \
	icon.font="$FONT_GLYPH:Regular:20.0" \
	icon.color=$ACCENT \
	icon.padding_left=2 \
	icon.padding_right=0 \
	label.drawing=off

# Bracket izquierdo neon (leftmost in cluster — added last on right)
sketchybar --add item cpu_lb right \
	--set cpu_lb icon="[" \
	icon.font="$FONT_MONO:Thin:32.0" \
	icon.color=$BRACKET_NEON \
	icon.padding_left=6 \
	icon.padding_right=2 \
	padding_left=2 \
	label.drawing=off
