#!/bin/bash
# Launch the saved waybar style. `bar.sh toggle` switches default <-> vertical first.
state="$HOME/.cache/waybar-style"
dir="$HOME/.config/waybar"

style=$(cat "$state" 2>/dev/null || echo default)
if [[ $1 == toggle ]]; then
    [[ $style == vertical ]] && style=default || style=vertical
    echo "$style" >"$state"
fi

pkill -x waybar
while pgrep -x waybar >/dev/null; do sleep 0.1; done

if [[ $style == vertical ]]; then
    exec waybar -c "$dir/vertical/config.jsonc" -s "$dir/vertical/style.css"
else
    exec waybar
fi
