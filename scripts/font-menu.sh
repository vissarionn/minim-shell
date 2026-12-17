#!/usr/bin/env bash

# List unique font families via fontconfig and pick with rofi/wofi
FONT=$(fc-list : family | sed 's/,.*//' | sort -u | rofi -dmenu -i -p "font")
# Or for wofi:
# FONT=$(fc-list : family | sed 's/,.*//' | sort -u | wofi --dmenu -i -p "font")

[ -z "$FONT" ] && exit 0

# Update your Theme state file / IPC here (matching how theme-menu.sh works)
# Example if Theme watches a file or uses qs ipc:
qs ipc call theme setFont "$FONT"
