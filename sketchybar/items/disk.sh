# ~/.config/sketchybar/items/disk.sh
# Cluster: [ disk_lb glyph LABEL/value graph disk_rb ]

# Bracket derecho neon (rightmost — added first on right)
sketchybar --add item disk_rb right \
	--set disk_rb icon="]" \
	padding_left=0 \
	icon.font="$FONT_MONO:Thin:32.0" \
	icon.color=$BRACKET_NEON \
	icon.padding_left=0 \
	icon.padding_right=4 \
	padding_left=-10 \
	label.drawing=off

# Graph (sparkline)
sketchybar --add graph disk_graph right 32 \
	--set disk_graph graph.color=$MUTED \
	graph.fill_color=0x40a9b1d6 \
	graph.line_width=1.0 \
	background.height=24 \
	background.color=$TRANSPARENT \
	padding_left=0 \
	padding_right=0 \
	padding_left=-10

# Column: LABEL (small) + value (big)
sketchybar --add item disk right \
	--set disk update_freq=60 \
	padding_left=0 \
	padding_right=0 \
	icon="DISK" \
	icon.font="$FONT_MONO:Bold:8.0" \
	icon.color=$MUTED \
	icon.padding_right=4 \
	icon.y_offset=7 \
	label.font="$FONT_MONO:Bold:11.0" \
	label.color=$FG \
	label.padding_left=-28 \
	label.padding_right=0 \
	label.y_offset=-5 \
	script="$PLUGIN_DIR/disk.sh"

# Glyph
sketchybar --add item disk_g right \
	--set disk_g icon="$ICON_DISK" \
	padding_left=0 \
	padding_right=5 \
	icon.font="$FONT_GLYPH:Regular:20.0" \
	icon.color=$MUTED \
	icon.padding_left=2 \
	icon.padding_right=0 \
	label.drawing=off

# Bracket izquierdo neon (leftmost in cluster — added last on right)
sketchybar --add item disk_lb right \
	--set disk_lb icon="[" \
	icon.font="$FONT_MONO:Thin:32.0" \
	icon.color=$BRACKET_NEON \
	icon.padding_left=6 \
	icon.padding_right=2 \
	padding_left=2 \
	label.drawing=off
