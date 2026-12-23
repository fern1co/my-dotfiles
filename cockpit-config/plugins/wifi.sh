#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/wifi.sh

source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/icons.sh"

# macOS 14+ — networksetup es lo único reliable ya que airport está deprecado
SSID=$(networksetup -getairportnetwork en0 2>/dev/null | awk -F': ' '{print $2}')

if [[ -z "$SSID" || "$SSID" == "You are not associated with an AirPort network." ]]; then
  sketchybar --set wifi icon="$ICON_WIFI_OFF" icon.color=$DIM label=""
else
  sketchybar --set wifi icon="$ICON_WIFI" icon.color=$OK label="$SSID"
fi
