#!/bin/sh
root=$(cd "$(dirname "$0")/.." && pwd)
img=$1

PATH="$PATH:$HOME/.cargo/bin:$HOME/.local/bin"
conf=${XDG_CONFIG_HOME:-$HOME/.config}

first() { head -n 1; }
expand() { sed "s|^~|$HOME|"; }
[ -z "$img" ] && command -v awww >/dev/null &&
    img=$(timeout 5 awww query 2>/dev/null | sed -n 's/.*currently displaying: image: //p' | first)
[ -z "$img" ] && command -v swww >/dev/null &&
    img=$(timeout 5 swww query 2>/dev/null | sed -n 's/.*currently displaying: image: //p' | first)
[ -z "$img" ] && command -v hyprctl >/dev/null &&
    img=$(timeout 5 hyprctl hyprpaper listactive 2>/dev/null |
          grep -oiE '/.*\.(png|jpe?g|webp|bmp|gif)' | first)
[ -z "$img" ] &&
    img=$(for p in $(pgrep -x swaybg 2>/dev/null); do
              tr '\0' '\n' < "/proc/$p/cmdline" | sed -n '/^\(-i\|--image\)$/{n;p;}'
          done | first | expand)
[ -z "$img" ] && [ -f "$conf/waypaper/config.ini" ] &&
    img=$(sed -n 's/^wallpaper *= *//p' "$conf/waypaper/config.ini" | first | expand)
[ -z "$img" ] && [ -f "$conf/hypr/hyprpaper.conf" ] &&
    img=$(sed -n 's/^[[:space:]]*path *= *//p' "$conf/hypr/hyprpaper.conf" | first | expand)

[ -f "$img" ] || { echo "no wallpaper found: set one with 'theme-menu.sh wallpaper /path'" >&2; exit 1; }
command -v matugen >/dev/null || { echo "matugen is not installed" >&2; exit 1; }

key="$img:$(stat -L -c %Y "$img")"
[ "$key" = "$2" ] && exit 0

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/config.toml" <<CFG
[config]

[templates.minimal]
input_path = '$root/matugen/shell.json'
output_path = '$tmp/palette.json'
CFG

run() { matugen -c "$tmp/config.toml" image "$img" -m dark "$@" </dev/null >"$tmp/log" 2>&1; }
run --source-color-index 0 || run || { echo "matugen failed: $(tail -n 3 "$tmp/log")" >&2; exit 1; }

printf '%s\n' "$key"
cat "$tmp/palette.json"
