#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/battery.sh

source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/icons.sh"

PCT=$(pmset -g batt | grep -Eo "\d+%" | head -1 | sed 's/%//')
CHARGING=$(pmset -g batt | grep -c "AC Power")

if [[ -z "$PCT" ]]; then
  sketchybar --set battery icon="$ICON_BATT_50" icon.color=$DIM label="—"
  exit 0
fi

# Glyph + color por nivel
if [[ $CHARGING -gt 0 ]]; then
  ICON="$ICON_BATT_CHARGE"
  COLOR=$NEON
elif [[ $PCT -ge 90 ]]; then
  ICON="$ICON_BATT_100"; COLOR=$OK
elif [[ $PCT -ge 65 ]]; then
  ICON="$ICON_BATT_75"; COLOR=$OK
elif [[ $PCT -ge 40 ]]; then
  ICON="$ICON_BATT_50"; COLOR=$WARN
elif [[ $PCT -ge 15 ]]; then
  ICON="$ICON_BATT_25"; COLOR=$WARN
else
  ICON="$ICON_BATT_0"; COLOR=$CRIT
fi

sketchybar --set battery icon="$ICON" icon.color=$COLOR             \
                         label="${PCT}%" label.color=$COLOR
