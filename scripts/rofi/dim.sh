#!/bin/bash
# Dim the focused monitor below its hardware minimum (wl-gammarelay-rs). 100% turns it off.

levels=(100 80 60 50 40 30 20 10)
current=$(sh "$HOME/.config/scripts/niri/brightness.sh" --dim-level) || exit

index=$(for l in "${levels[@]}"; do
    [[ "$l" == "$current" ]] && echo "$l% (Active)" || echo "$l%"
done | rofi \
    -dmenu -i -no-custom \
    -format i \
    -config "$HOME/.config/rofi/minimal-menu.rasi")
[[ -z "$index" ]] && exit

sh "$HOME/.config/scripts/niri/brightness.sh" --dim "${levels[$index]}"
