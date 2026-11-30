#!/bin/bash
# Countdown timer, notifies and plays a sound when done. Type any number for custom minutes.
# Run again while a timer is going to pause, resume or stop it.
# The desktop Focus widget (quickshell) reads $STATE and drives the same timer:
#   timer.sh start <min> | toggle | stop

# Any wav/ogg/oga/flac file works here
SOUND="$HOME/.config/scripts/rofi/assets/sounds/alarm-elapsed-new.wav"
RUN="${XDG_RUNTIME_DIR:-/tmp}"
# One line, written only on start/pause/resume/stop (watchers get no per-second churn):
#   idle 0 0 | running <end epoch> <total s> | paused <left s> <total s>
STATE="$RUN/timer.state"
PIDFILE="$RUN/timer.pid" # the waiting process group; killed on pause/stop

read -r state arg total 2>/dev/null <"$STATE"
now=$(date +%s)
# a running timer whose end passed without ringing (killed waiter) is over
[[ $state == running ]] && ((arg <= now)) && state=idle

stop_waiter() {
    [[ -s $PIDFILE ]] && kill -- -"$(cat "$PIDFILE")" 2>/dev/null
    rm -f "$PIDFILE"
}

run() { # <left s> <total s>: wait in its own process group, then ring
    stop_waiter
    echo "running $((now + $1)) $2" >"$STATE"
    setsid bash -c '
        sleep "$1" || exit
        echo "idle 0 0" >"$2"; rm -f "$3"
        notify-send -u critical "timer" "$(($4 / 60)) min is up." -t 3000
        for _ in 1 2 3 4 5; do pw-play --volume 0.2 "$5" && sleep 0.4; done
    ' _ "$1" "$STATE" "$PIDFILE" "$2" "$SOUND" >/dev/null 2>&1 &
    echo $! >"$PIDFILE"
}

start() {
    run $(($1 * 60)) $(($1 * 60))
    notify-send -u low "timer" "$1 min started." -t 3000
}

toggle() {
    case $state in
    running)
        stop_waiter
        echo "paused $((arg - now)) $total" >"$STATE"
        notify-send -u low "timer" "paused."
        ;;
    paused)
        run "$arg" "$total"
        notify-send -u low "timer" "resumed."
        ;;
    esac
}

stop() {
    stop_waiter
    echo "idle 0 0" >"$STATE"
    notify-send -u low "timer" "stopped."
}

case $1 in
start) [[ $2 =~ ^[0-9]+$ ]] && start "$2" ;;
toggle) toggle ;;
stop) stop ;;
"")
    if [[ $state == running || $state == paused ]]; then
        left=$arg
        [[ $state == running ]] && left=$((arg - now)) toggle_label=pause state_label=left || toggle_label=resume state_label=paused
        choice=$(echo -e "$toggle_label\nstop" | rofi -dmenu \
            -mesg "$(printf '%d:%02d %s' $((left / 60)) $((left % 60)) "$state_label")" \
            -config "$HOME/.config/rofi/minimal-menu.rasi")
        case $choice in
        pause | resume) toggle ;;
        stop) stop ;;
        esac
        exit
    fi
    mins=$(
        echo -e "5\n10\n25\n50" | rofi \
            -theme-str 'entry{placeholder: "duration (min)";} listview { lines: 4; }' \
            -dmenu \
            -config "$HOME/.config/rofi/minimal.rasi"
    )
    [[ "$mins" =~ ^[0-9]+$ ]] && start "$mins"
    ;;
esac
