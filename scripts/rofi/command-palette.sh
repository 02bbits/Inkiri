#!/bin/bash
# Command palette. Type a name or its number; a unique match launches instantly.

SCRIPTS="$HOME/.config/scripts/rofi"
CONFIG="$HOME/.config/rofi/command-palette.rasi"

# icon|command|script — numbers come from the order, so add or move lines freely
commands="\
󰖩|wifi|wifi.sh
|bluetooth|bluetooth.sh
|appsets|appgroups.sh
󰈞|find|filefinder.sh
|clipboard|clipboard.sh
|weather|weather.sh
󰋩|wallpaper|wallpaper.sh
󰈈|ocr|ocr.sh
|qrscan|qr.sh
|pick-color|colorpicker.sh
󰈮|snippets|snippets.sh
󰎆|player|media.sh
󱎫|timer|timer.sh
󰴜|open-link|link.sh
󰖟|web-search|websearch.sh
|dotfiles|config.sh
|audio-out|audio.sh
󰃝|dim|dim.sh
󰌌|keybinds|keys.sh
|screentime|screentime.sh
󰋹|imagesearch|reverse-image.sh"

# Unused:
# ⏻|power|power.sh
# 󰍹|display|display.sh

mapfile -t scripts < <(cut -d'|' -f3 <<<"$commands")

source "$SCRIPTS/glyph-icon.sh"

# Rows are "name<TAB>01" plus an icon image (see glyph-icon.sh for why it's an image).
# The number stays plain text so typing it matches.
rows() {
    local n=0 icon name script
    while IFS='|' read -r icon name script; do
        n=$((n + 1))
        printf '%s\t%02d\0icon\x1f%s\n' "$name" "$n" "$(glyph_icon "$icon")"
    done <<<"$commands"
}

# Exit existing rofis
if pgrep -x rofi; then
    pkill rofi
else
    chosen_index=$(rows | rofi \
        -dmenu -i \
        -matching prefix \
        -auto-select \
        -format i \
        -theme-str "textbox-k3 { content: \"01–${#scripts[@]}\"; }" \
        -config "$CONFIG")
fi

[[ -z "$chosen_index" ]] && exit

bash "$SCRIPTS/${scripts[$chosen_index]}"
