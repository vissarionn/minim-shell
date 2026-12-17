#!/bin/sh
# usage: palette.sh [wallpaper-override] [last-key]
# Prints "<key>\n<palette json>", or nothing if the wallpaper is unchanged.
root=$(cd "$(dirname "$0")/.." && pwd)
img=$1

first() { head -n 1; }
[ -z "$img" ] && command -v awww >/dev/null &&
    img=$(awww query 2>/dev/null | sed -n 's/.*currently displaying: image: //p' | first)
[ -z "$img" ] && command -v swww >/dev/null &&
    img=$(swww query 2>/dev/null | sed -n 's/.*currently displaying: image: //p' | first)
[ -z "$img" ] && command -v hyprctl >/dev/null &&
    img=$(hyprctl hyprpaper listactive 2>/dev/null |
          grep -oiE '/.*\.(png|jpe?g|webp|bmp|gif)' | first)

[ -f "$img" ] || { echo "no wallpaper found: set one with 'theme-menu.sh wallpaper /path'" >&2; exit 1; }
command -v matugen >/dev/null || { echo "matugen is not installed" >&2; exit 1; }

key="$img:$(stat -L -c %Y "$img")"
[ "$key" = "$2" ] && exit 0

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

# Our own config, so your matugen setup is never touched
cat > "$tmp/config.toml" <<CFG
[config]

[templates.minimal]
input_path = '$root/matugen/shell.json'
output_path = '$tmp/palette.json'
CFG

run() { matugen -c "$tmp/config.toml" image "$img" -m dark "$@" </dev/null >"$tmp/log" 2>&1; }
# matugen 4 needs the index to avoid an interactive prompt; 3 lacks the flag
run --source-color-index 0 || run || { echo "matugen failed: $(tail -n 3 "$tmp/log")" >&2; exit 1; }

printf '%s\n' "$key"
cat "$tmp/palette.json"
