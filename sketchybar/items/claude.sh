# ~/.config/sketchybar/items/claude.sh
# Cluster: [ claude_lb glyph LABEL/value graph claude_rb ]

# Bracket derecho neon (rightmost — added first on right)
sketchybar --add item claude_rb right \
	--set claude_rb icon="]" \
	padding_left=0 \
	icon.font="$FONT_MONO:Thin:32.0" \
	icon.color=$BRACKET_NEON \
	icon.padding_left=0 \
	icon.padding_right=4 \
	padding_left=-10 \
	label.drawing=off

# Graph (sparkline)
sketchybar --add graph claude_graph right 32 \
	--set claude_graph graph.color=$ORANGE \
	graph.fill_color=0x40ff9e64 \
	graph.line_width=1.0 \
	background.height=24 \
	background.color=$TRANSPARENT \
	padding_left=0 \
	padding_right=0 \
	padding_left=-10

# Column: LABEL (small) + value (big)
sketchybar --add item claude right \
	--set claude update_freq=60 \
	padding_left=0 \
	padding_right=0 \
	icon="CLAUDE" \
	icon.font="$FONT_MONO:Bold:8.0" \
	icon.color=$ORANGE \
	icon.padding_right=4 \
	icon.y_offset=7 \
	label.font="$FONT_MONO:Bold:11.0" \
	label.color=$FG \
	label.padding_left=-38 \
	label.padding_right=0 \
	label.y_offset=-5 \
	script="$PLUGIN_DIR/claude.sh"

# Glyph
sketchybar --add item claude_g right \
	--set claude_g icon="$ICON_CLAUDE" \
	padding_left=0 \
	padding_right=5 \
	icon.font="$FONT_GLYPH:Regular:20.0" \
	icon.color=$ORANGE \
	icon.padding_left=2 \
	icon.padding_right=0 \
	label.drawing=off

# Bracket izquierdo neon (leftmost in cluster — added last on right)
sketchybar --add item claude_lb right \
	--set claude_lb icon="[" \
	icon.font="$FONT_MONO:Thin:32.0" \
	icon.color=$BRACKET_NEON \
	icon.padding_left=6 \
	icon.padding_right=2 \
	padding_left=2 \
	label.drawing=off
