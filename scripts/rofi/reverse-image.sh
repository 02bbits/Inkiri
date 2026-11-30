#!/bin/bash
# Reverse image search: clipboard image, a picked file, or a screen region -> matching local images
# (works for crops and rescaled copies). Matching and the index live in revimg.py.

DIR="$(dirname "$0")"
source "$DIR/glyph-icon.sh"
MENU="$HOME/.config/rofi/minimal-menu-icons.rasi"
THUMBS="$HOME/.cache/revimg/thumbs"

tmp=$(mktemp --suffix=.png)
trap 'rm -f "$tmp"' EXIT

sources="󰅌|clipboard image
|pick a file
󰒉|screen region"

choice=$(while IFS='|' read -r icon name; do
    printf '%s\0icon\x1f%s\n' "$name" "$(glyph_icon "$icon")"
done <<<"$sources" | rofi -dmenu -i -no-custom -format i -mesg "search for this image in your files" -config "$MENU")

case "$choice" in
0)
    type=$(wl-paste --list-types | grep -m1 '^image/') || {
        notify-send -u low "Image search" "No image in clipboard."
        exit 1
    }
    wl-paste --type "$type" >"$tmp"
    query="$tmp"
    ;;
1)
    query=$(zenity --file-selection --title="Search for this image" \
        --file-filter="Images | *.png *.jpg *.jpeg *.webp *.gif *.bmp *.PNG *.JPG *.JPEG *.WEBP *.GIF *.BMP") || exit
    ;;
2)
    region=$(slurp) || exit
    grim -g "$region" "$tmp"
    query="$tmp"
    ;;
*) exit ;;
esac

notify-send -u low "Image search" "Searching…"

# results come NUL-terminated as "inliers<TAB>path" — file names may contain newlines
paths=()
names=()
scores=()
thumbs=()
mkdir -p "$THUMBS"
while IFS=$'\t' read -r -d '' inliers path; do
    thumb="$THUMBS/$(printf '%s' "$path" | md5sum | cut -c1-32).png"
    [[ "$thumb" -nt "$path" ]] ||
        magick "$path[0]" -thumbnail 128x128^ -gravity center -extent 128x128 "$thumb" 2>/dev/null
    paths+=("$path")
    names+=("$(basename "${path//$'\n'/ }")")
    scores+=("$inliers")
    thumbs+=("$thumb")
done < <(python3 "$DIR/revimg.py" search "$query" --notify 2>/dev/null)

if ((${#paths[@]} == 0)); then
    notify-send -u low "Image search" "No matching images found."
    exit
fi

# thumbnails replace the glyph tiles; the number is how many points matched geometrically
# (bash strings can't hold NUL, so the \0icon row option is added only here by printf)
index=$(for i in "${!paths[@]}"; do
    printf '%s\t%s\0icon\x1f%s\n' "${names[$i]}" "${scores[$i]}" "${thumbs[$i]}"
done | rofi -dmenu -i -no-custom -format i \
    -mesg "${#paths[@]} match(es) — strongest first" \
    -theme-str 'window { width: 640px; } element-icon { size: 56px; padding: 0px; border-radius: 8px; } element-text { tab-stops: [460px]; }' \
    -config "$MENU")
[[ -z "$index" ]] && exit

xdg-open "${paths[$index]}"
