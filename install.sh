#!/usr/bin/env bash
# Install the Ink niri desktop: packages (Fedora only) and configs into ~/.config.
# Every change is listed first and only happens after you answer y.
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"

bold() { printf '\n\033[1m%s\033[0m\n' "$*"; }
ask() { local r; read -rp "$1 [y/N] " r </dev/tty; [[ $r == [yY]* ]]; }
list() { printf '  %s\n' "$@"; }

[[ $EUID -ne 0 ]] || { echo "Run as your user, not root (sudo is asked for when needed)."; exit 1; }

# Fedora package names. Terra-only ones are marked; everything else is in Fedora's own repos.
pkgs=(
    # desktop
    niri waybar rofi quickshell SwayNotificationCenter swayidle wlogout copyq cliphist fcitx5
    awww swaylock-effects                                            # terra
    # system
    brightnessctl ddcutil playerctl wireplumber network-manager-applet blueman bluez
    power-profiles-daemon NetworkManager libnotify
    # apps
    neovim fastfetch mpv zsh git
    ghostty zellij yazi zed                                          # terra
    # tools the scripts call
    grim slurp wl-clipboard tesseract zbar jq fzf fd-find bat eza zoxide thefuck
    ImageMagick zenity 7zip curl python3
    # fonts and cursor
    rsms-inter-fonts
    firacode-nerd-fonts belleve-invis-iosevka-etoile-fonts bibata-cursor-theme   # terra
)

. /etc/os-release
bold "Detected: ${PRETTY_NAME:-unknown distro}"

# ── Packages ───────────────────────────────────────────────────
if [[ ${ID:-} == fedora ]]; then
    if ! dnf repolist --enabled 2>/dev/null | grep -q '^terra '; then
        bold "The Terra repo (terra.fyralabs.com) is not enabled."
        echo "It provides ghostty, zellij, yazi, zed, awww, swaylock-effects and the fonts/cursor."
        if ask "Enable Terra (installs the terra-release package)?"; then
            sudo dnf install -y --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release
        fi
    fi

    # swaylock-effects replaces plain swaylock; they can't both be installed.
    if rpm -q --quiet swaylock && ! rpm -q --quiet swaylock-effects; then
        bold "Plain swaylock is installed; this lock screen config needs swaylock-effects."
        ask "Swap swaylock for swaylock-effects (removes swaylock)?" && sudo dnf swap -y swaylock swaylock-effects
    fi

    missing=()
    for p in "${pkgs[@]}"; do rpm -q --quiet "$p" || missing+=("$p"); done
    if ((${#missing[@]})); then
        bold "Missing packages (${#missing[@]}):"
        list "${missing[@]}"
        # dnf shows its own transaction summary and asks again before installing.
        ask "Install them with dnf?" && sudo dnf install "${missing[@]}"
    else
        bold "All packages are already installed."
    fi

    if ! command -v wl-gammarelay-rs >/dev/null; then
        bold "wl-gammarelay-rs (dimming below 0% brightness) isn't packaged; it builds with cargo from git."
        if ask "Build and install it into ~/.cargo/bin$(command -v cargo >/dev/null || echo ' (installs cargo with dnf first)')?"; then
            command -v cargo >/dev/null || sudo dnf install cargo
            cargo install --git https://github.com/MaxVerevkin/wl-gammarelay-rs
        fi
    fi
else
    bold "Package install only supports Fedora. Install these yourself (Fedora names, yours may differ):"
    list "${pkgs[@]}" "wl-gammarelay-rs (cargo install --git https://github.com/MaxVerevkin/wl-gammarelay-rs)"
    ask "Continue with the configs anyway?" || exit 0
fi

# ── oh-my-zsh (.zshrc needs it and the zsh-syntax-highlighting plugin) ──
omz=$HOME/.oh-my-zsh
if [[ ! -d $omz ]]; then
    bold "oh-my-zsh is not installed (~/.oh-my-zsh)."
    ask "Clone oh-my-zsh into ~/.oh-my-zsh?" && git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh "$omz"
fi
hl=${ZSH_CUSTOM:-$omz/custom}/plugins/zsh-syntax-highlighting
if [[ -d $omz && ! -d $hl ]]; then
    bold "The zsh-syntax-highlighting plugin is missing."
    ask "Clone it into $hl?" && git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting "$hl"
fi

# ── Configs ────────────────────────────────────────────────────
# Backup name: <name>_bak, or <name>_bak.<timestamp> if that is taken too.
bak() { local b=${1}_bak; [[ -e $b || -L $b ]] && b=$b.$(date +%Y%m%d-%H%M%S); echo "$b"; }

tilde() { echo "~${1#"$HOME"}"; }

install_one() { # source target
    local src=$1 dst=$2 b
    if [[ -e $dst || -L $dst ]]; then
        b=$(bak "$dst")
        ask "$(tilde "$dst") exists: move it to $(tilde "$b") and install the new one?" || { echo "  skipped"; return; }
        mv -- "$dst" "$b"
    else
        ask "$(tilde "$dst") doesn't exist: create it?" || { echo "  skipped"; return; }
    fi
    cp -r -- "$src" "$dst"
    echo "  installed"
}

mkdir -p "$HOME/.config"
apps=()
for d in */; do d=${d%/}; [[ $d == zsh ]] || apps+=("$d"); done

bold "Configs (each one asks before changing anything):"
for a in "${apps[@]}"; do
    t=$HOME/.config/$a
    if [[ -e $t || -L $t ]]; then echo "  $a: exists, would be backed up to ${a}_bak"; else echo "  $a: new"; fi
done
[[ -e $HOME/.zshrc ]] && echo "  ~/.zshrc: exists, would be backed up to .zshrc_bak" || echo "  ~/.zshrc: new"
echo
for a in "${apps[@]}"; do install_one "$a" "$HOME/.config/$a"; done
install_one zsh/.zshrc "$HOME/.zshrc"

bold "Done."
echo "Next: list your monitors in ~/.config/niri/monitor.kdl (\`niri msg outputs\` shows them),"
echo "then log out and pick Niri from your display manager."
