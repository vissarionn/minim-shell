#!/bin/sh
pkill -x rofi && exit 0

root=$(cd "$(dirname "$0")/.." && pwd)
command -v rofi >/dev/null || { echo "rofi is not installed" >&2; exit 1; }
qs=$(command -v qs || command -v quickshell)

look=""
[ -n "$qs" ] && look=$("$qs" -p "$root" ipc call theme colors 2>/dev/null)
case $look in
    "#"*) ;;
    *) look='#0e0e0e #e4e4e4 #e4e4e4 #2a2a2a #1a1a1a #777777
JetBrains Mono
2
0' ;;
esac

line() { printf '%s\n' "$look" | sed -n "$1p"; }
read -r bg fg accent border surface dim <<COLORS
$(line 1)
COLORS
font=$(line 2 | tr -d '"\\')
radius=$(line 3)
icons=-no-show-icons
[ "$(line 4)" = 1 ] && icons=-show-icons

theme=$(mktemp --suffix=.rasi) || exit 1
trap 'rm -f "$theme"' EXIT
cat > "$theme" <<RASI
* { background-color: transparent; text-color: $fg; font: "$font 10"; }
window { width: 420px; background-color: $bg; border: 1px; border-color: $border; border-radius: ${radius}px; }
mainbox { padding: 12px; spacing: 8px; children: [ inputbar, listview ]; }
inputbar { padding: 8px 10px; spacing: 10px; background-color: $surface; border-radius: ${radius}px; children: [ prompt, entry ]; }
prompt { text-color: $dim; }
entry { placeholder: "search"; placeholder-color: $dim; }
listview { lines: 8; columns: 1; spacing: 2px; fixed-height: true; scrollbar: false; }
element { padding: 6px 10px; spacing: 10px; border-radius: ${radius}px; }
element selected { background-color: $accent; text-color: $bg; }
element-icon { size: 16px; }
element-text { text-color: inherit; vertical-align: 0.5; }
RASI

rofi -show drun -display-drun run -drun-display-format "{name}" "$icons" -theme "$theme"
