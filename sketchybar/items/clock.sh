# ~/.config/sketchybar/items/clock.sh
# Reloj central HUD: [ HH:MM:SS / MON · 04 MAY · 2026 ]
# Brackets neon glow

# Bracket izquierdo
sketchybar --add item clock_lb center \
	--set clock_lb icon="[" \
	icon.font="$FONT_MONO:Thin:36.0" \
	icon.color=$NEON \
	icon.padding_left=8 \
	icon.padding_right=2 \
	label.drawing=off

# Reloj — HH:MM grande + DATE pequeño debajo (stack)
sketchybar --add item clock center \
	--set clock update_freq=1 \
	icon.font="$FONT_MONO:Bold:24.0" \
	icon.color=$NEON \
	icon.padding_left=6 \
	icon.padding_right=6 \
	icon.y_offset=5 \
	label.font="$FONT_MONO:Bold:8.0" \
	label.color=$DIM \
	label.padding_left=-105 \
	label.padding_right=0 \
	label.y_offset=-12 \
	script="$PLUGIN_DIR/clock.sh"

# Bracket derecho
sketchybar --add item clock_rb center \
	--set clock_rb icon="]" \
	icon.font="$FONT_MONO:Thin:36.0" \
	icon.color=$NEON \
	icon.padding_left=2 \
	icon.padding_right=8 \
	label.drawing=off
