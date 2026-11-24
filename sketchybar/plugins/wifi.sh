#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/wifi.sh
# Solo el ícono — sin SSID label (matchea el diseño minimalista).

source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/icons.sh"

# macOS 14+: ipconfig getsummary funciona (networksetup -getairportnetwork está deprecado).
SSID=$(ipconfig getsummary en0 2>/dev/null | awk -F': ' '/SSID : / {print $2; exit}')

if [[ -z "$SSID" ]]; then
  sketchybar --set wifi icon="$ICON_WIFI_OFF" icon.color=$DIM label.drawing=off
else
  sketchybar --set wifi icon="$ICON_WIFI" icon.color=$OK label.drawing=off
fi
