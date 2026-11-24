#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/clock.sh
# icon = HH:MM:SS (grande), label = DOW · DD MON · YYYY (pequeño)

TIME=$(date '+%H:%M:%S')
DATE=$(date '+%a · %d %b · %Y' | tr '[:lower:]' '[:upper:]')

sketchybar --set clock icon="$TIME" label="$DATE"
