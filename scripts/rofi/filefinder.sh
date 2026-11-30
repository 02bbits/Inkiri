#!/bin/bash
# Everything-style finder: fuzzy-search files and folders under ~, open with the default app (folders open in the file manager).
# Excluded: the Windows mount (~1M files on NTFS) and build trees; ~/Applications is searched 3 levels deep. fd also skips .gitignore'd paths.
# Hidden paths: only ~/.config (3 levels) and ~'s own dotfiles; all of them is ~2M entries of app caches.
# -L follows the stow symlinks there. fd ends folders with "/", so they stay told apart from files.

selection=$(
    {
        fd . "$HOME" --type f --type d \
            -E /Mounts -E /Applications -E /deps -E /go -E /R
        fd . "$HOME/.config" -H -L --max-depth 3 --type f --type d -E .git
        fd '^\.' "$HOME" -H -L --max-depth 1 --type f --type d
        # shallow only: Vivado alone is ~600k files
        fd . "$HOME/Applications" --max-depth 3 --type f --type d
    } 2>/dev/null |
        sed "s;^$HOME;~;" |
        rofi -dmenu -i \
            -sort -sorting-method fzf \
            -disable-history -no-custom \
            -p "Find: " \
            -config "$HOME/.config/rofi/filefinder.rasi"
)

[[ -z "$selection" ]] && exit

xdg-open "${selection/#\~/$HOME}"
