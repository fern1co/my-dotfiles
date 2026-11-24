# ~/.config/sketchybar/items/k8s.sh
# Cluster: [ k8s_lb glyph CTX·NS/ctx-ns dot k8s_rb ]

# Bracket izquierdo neon
sketchybar --add item k8s_lb left \
	--set k8s_lb icon="[" \
	icon.font="$FONT_MONO:Thin:32.0" \
	icon.color=$BRACKET_NEON \
	icon.padding_left=6 \
	icon.padding_right=2 \
	padding_left=2 \
	label.drawing=off

# Glyph
sketchybar --add item k8s_g left \
	--set k8s_g icon="$ICON_K8S" \
	padding_left=0 \
	padding_right=5 \
	icon.font="$FONT_GLYPH:Regular:20.0" \
	icon.color=$ACCENT \
	icon.padding_left=2 \
	icon.padding_right=0 \
	label.drawing=off

# Column: CTX · NS (small) + ctx / ns (big)
sketchybar --add item k8s left \
	--set k8s update_freq=15 \
	padding_left=0 \
	padding_right=0 \
	icon="CTX · NS" \
	icon.font="$FONT_MONO:Bold:8.0" \
	icon.color=$ACCENT \
	icon.padding_right=4 \
	icon.y_offset=7 \
	label.font="$FONT_MONO:Bold:11.0" \
	label.color=$FG \
	label.padding_left=-50 \
	label.padding_right=0 \
	label.y_offset=-5 \
	script="$PLUGIN_DIR/k8s.sh"

# Health dot — color set by plugin
sketchybar --add item k8s_dot left \
	--set k8s_dot icon.drawing=off \
	padding_left=2 \
	padding_right=0 \
	label="●" \
	label.font="$FONT_MONO:Bold:11.0" \
	label.color=$OK \
	label.padding_right=0 \
	label.y_offset=-5

# Bracket derecho neon
sketchybar --add item k8s_rb left \
	--set k8s_rb icon="]" \
	padding_left=4 \
	icon.font="$FONT_MONO:Thin:32.0" \
	icon.color=$BRACKET_NEON \
	icon.padding_left=0 \
	icon.padding_right=4 \
	label.drawing=off
