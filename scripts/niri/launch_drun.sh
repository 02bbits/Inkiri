#!/bin/bash

# Enter prefered dmenu
menu=rofi

if pgrep -x $menu; then
    pkill $menu
elif [ $menu = wofi ]; then
    wofi --show drun
else
    rofi -show drun -sorting-method fzf -sort -config $HOME/.config/rofi/minimal.rasi
fi
