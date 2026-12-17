#!/bin/sh
root=$(cd "$(dirname "$0")/.." && pwd)
PATH="$PATH:$HOME/.cargo/bin:$HOME/.local/bin"
qs=$(command -v qs || command -v quickshell)

fail() {
    echo "$1" >&2
    command -v notify-send >/dev/null && notify-send "theme menu" "$1"
    command -v rofi >/dev/null && rofi -e "$1"
    exit 1
}
[ -n "$qs" ] || fail "quickshell not found in PATH"
command -v rofi >/dev/null || fail "rofi is not installed"

call() { "$qs" -p "$root" ipc call theme "$@"; }

if [ "$1" = wallpaper ]; then
    [ -n "$2" ] && img=$(realpath "$2") || img=""
    call wallpaper "$img"
    exit
fi

colors=$(call colors 2>&1) || fail "cannot reach the shell: $colors"
font=$(printf '%s\n' "$colors" | sed -n 2p | tr -d '"\\')
radius=$(printf '%s\n' "$colors" | sed -n 3p)
read -r bg fg accent border _ <<COLORS
$(printf '%s\n' "$colors" | head -n 1)
COLORS

theme=$(mktemp --suffix=.rasi) || exit 1
trap 'rm -f "$theme"' EXIT
cat > "$theme" <<RASI
* { background-color: transparent; text-color: $fg; font: "$font 10"; }
window { width: 260px; background-color: $bg; border: 1px; border-color: $border; border-radius: ${radius:-2}px; }
mainbox { padding: 8px; spacing: 6px; children: [ message, listview ]; }
textbox { padding: 2px 8px; }
listview { lines: 3; spacing: 2px; scrollbar: false; }
element { padding: 6px 8px; border-radius: ${radius:-2}px; }
element selected { background-color: $accent; text-color: $bg; }
element-text { text-color: inherit; }
RASI

row=0
[ "$(call current)" = adaptive ] && row=1
msg=$(call status)
[ -z "$msg" ] && msg="colour scheme"

choice=$(printf '%s\n' "Monochrome" "Adaptive" "Refresh from wallpaper" |
    rofi -dmenu -i -no-custom -p theme -theme "$theme" -selected-row "$row" \
         -mesg "$(printf '%s' "$msg" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')")

case $choice in
    Monochrome) call scheme monochrome ;;
    Adaptive)   call scheme adaptive ;;
    Refresh*)   call refresh ;;
esac
