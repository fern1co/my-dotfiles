# ~/.config/sketchybar/items/git.sh
# Cluster: [ git_lb glyph BRANCH/main +N -M git_rb ]

# Bracket izquierdo neon
sketchybar --add item git_lb left \
	--set git_lb icon="[" \
	icon.font="$FONT_MONO:Thin:32.0" \
	icon.color=$BRACKET_NEON \
	icon.padding_left=6 \
	icon.padding_right=2 \
	padding_left=2 \
	label.drawing=off

# Glyph
sketchybar --add item git_g left \
	--set git_g icon="$ICON_GIT" \
	padding_left=0 \
	padding_right=5 \
	icon.font="$FONT_GLYPH:Regular:20.0" \
	icon.color=$MAGIC \
	icon.padding_left=2 \
	icon.padding_right=0 \
	label.drawing=off

# Column: BRANCH (small) + main (big)
sketchybar --add item git left \
	--set git update_freq=10 \
	padding_left=0 \
	padding_right=0 \
	icon="BRANCH" \
	icon.font="$FONT_MONO:Bold:8.0" \
	icon.color=$MAGIC \
	icon.padding_right=4 \
	icon.y_offset=7 \
	label.font="$FONT_MONO:Bold:11.0" \
	label.color=$FG \
	label.padding_left=-38 \
	label.padding_right=0 \
	label.y_offset=-5 \
	script="$PLUGIN_DIR/git.sh" \
	--subscribe git git_update front_app_switched

# Counter +N (orange) — set by plugin
sketchybar --add item git_add left \
	--set git_add icon.drawing=off \
	padding_left=2 \
	padding_right=0 \
	label.font="$FONT_MONO:Bold:11.0" \
	label.color=$WARN \
	label.padding_right=0 \
	label.y_offset=-5 \
	drawing=off

# Counter -N (red) — set by plugin
sketchybar --add item git_del left \
	--set git_del icon.drawing=off \
	padding_left=2 \
	padding_right=0 \
	label.font="$FONT_MONO:Bold:11.0" \
	label.color=$CRIT \
	label.padding_right=0 \
	label.y_offset=-5 \
	drawing=off

# Bracket derecho neon
sketchybar --add item git_rb left \
	--set git_rb icon="]" \
	padding_left=4 \
	icon.font="$FONT_MONO:Thin:32.0" \
	icon.color=$BRACKET_NEON \
	icon.padding_left=0 \
	icon.padding_right=4 \
	label.drawing=off
