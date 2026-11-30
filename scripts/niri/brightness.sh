#!/bin/bash
# Brightness of the focused monitor. Hardware first (eDP: brightnessctl, external: DDC/CI);
# below hardware 0% it keeps dimming in software through wl-gammarelay-rs (per output, no flicker).
# usage: brightness.sh --inc | --dec | --dim <10-100> | --dim-level

step=3     # hardware %
dstep=5    # software %
run="${XDG_RUNTIME_DIR:-/tmp}"

# one press at a time: overlapping ddcutil calls on the same bus fail their reads
exec 9>"$run/brightness.lock"
flock 9

output=$(niri msg -j focused-output | jq -r .name)
# wl-gammarelay-rs (git version; 0.3.2 has no /outputs) names outputs with _ for -
relay() { busctl --user "$1" rs.wl-gammarelay "/outputs/${output//-/_}" rs.wl.gammarelay Brightness "${@:2}"; }
if ! busctl --user status rs.wl-gammarelay >/dev/null 2>&1; then
    setsid -f "$HOME/.cargo/bin/wl-gammarelay-rs" run >/dev/null 2>&1 9>&-
    sleep 0.3
fi
dim=$(relay get-property | awk '{printf "%d", $2 * 100 + 0.5}')
[[ $dim =~ ^[0-9]+$ ]] || { notify-send -u low "Brightness" "wl-gammarelay-rs has no $output"; exit 1; }

set_dim() {
    dim=$(($1 < 10 ? 10 : $1 > 100 ? 100 : $1))
    relay set-property d "$(awk -v d="$dim" 'BEGIN {print d / 100}')"
}

if [[ $output == eDP* ]]; then
    hw_get() { brightnessctl -m | cut -d, -f4 | tr -d %; }
    hw_set() { brightnessctl -q set "$1%"; }
else
    # DRM connector -> i2c bus; bus numbers can change across boots, so cache per boot
    busfile="$run/ddc-bus-$output"
    [[ -s $busfile ]] || ddcutil detect --brief 2>/dev/null |
        awk -v c="$output" '/I2C bus/ {b = $NF; sub(".*-", "", b)} /DRM connector/ && $NF ~ "-" c "$" {print b}' >"$busfile"
    bus=$(cat "$busfile")
    [[ -z $bus ]] && { rm -f "$busfile"; notify-send -u low "Brightness" "$output has no DDC/CI"; exit 1; }
    ddc() { ddcutil -b "$bus" --sleep-multiplier 0.1 "$@"; }
    hw_get() { ddc getvcp 10 --brief | awk '{print $4}'; }
    hw_set() { ddc --noverify setvcp 10 "$1"; }
fi

case "$1" in
--inc)
    if ((dim < 100)); then set_dim $((dim + dstep)); new=0
    else
        new=$(hw_get); [[ $new =~ ^[0-9]+$ ]] || exit 1
        new=$((new + step > 100 ? 100 : new + step)); hw_set "$new"
    fi ;;
--dec)
    new=$(hw_get)
    # a failed read is empty, not 0; reading it as 0 would start the software dim
    [[ $new =~ ^[0-9]+$ ]] || exit 1
    if ((new > 0)); then new=$((new - step < 0 ? 0 : new - step)); hw_set "$new"
    else set_dim $((dim - dstep)); fi ;;
--dim) set_dim "$2"; exit ;;
--dim-level) echo "$dim"; exit ;;
*) echo "usage: $0 --inc | --dec | --dim <10-100> | --dim-level" >&2; exit 1 ;;
esac

# for the quickshell brightness OSD: "<output> <percent> <dimmed>"
if ((dim < 100)); then echo "$output $dim 1"; else echo "$output $new 0"; fi >"$run/brightness-osd"
