#!/bin/bash
# Suspend after 2 minutes with the lid closed and no external display.
# Started from autostart.lua through systemd-inhibit, which stops logind from
# suspending on lid close by itself while this runs.

LIMIT=120
POLL=2

lid_closed() { grep -q closed /proc/acpi/button/lid/LID/state; }

external_display() {
    local f
    for f in /sys/class/drm/card*-*/status; do
        [[ $f == *-eDP-* ]] && continue
        [[ $(<"$f") == connected ]] && return 0
    done
    return 1
}

since=
last=$EPOCHSECONDS
while true; do
    now=$EPOCHSECONDS
    # A gap between checks means the laptop was asleep: start counting again
    (( now - last > POLL + 10 )) && since=
    last=$now

    if lid_closed && ! external_display; then
        if [[ -z $since ]]; then
            since=$now
            logger -t lid-suspend "lid closed, no external display: suspending in ${LIMIT}s"
        elif (( now - since >= LIMIT )); then
            logger -t lid-suspend "suspending"
            since=
            systemctl suspend
        fi
    elif [[ -n $since ]]; then
        since=
        logger -t lid-suspend "lid opened or external display connected: suspend cancelled"
    fi
    sleep "$POLL"
done
