#!/usr/bin/env bash
# hyprsunset presets for the brightness popup.
#   nightlight.sh off       no color filter (stops hyprsunset)
#   nightlight.sh sunset    your normal schedule (hyprsunset.conf profiles)
#   nightlight.sh dark      very muted, for dark rooms (2000K, gamma 40%)
#   nightlight.sh set T G   custom temperature (K) and gamma (%); starts hyprsunset if needed
#   nightlight.sh status    prints the active preset: off | sunset | dark | custom

STATE="${XDG_RUNTIME_DIR:-/tmp}/nightlight-preset"

restart() {  # restart [args...]  (waits for the old instance to exit)
    pkill -x hyprsunset
    for _ in $(seq 20); do pgrep -x hyprsunset >/dev/null || break; sleep 0.1; done
    setsid -f hyprsunset "$@" >/dev/null 2>&1 </dev/null
}

case "${1:-status}" in
    off)    pkill -x hyprsunset; echo off > "$STATE" ;;
    sunset) restart; echo sunset > "$STATE" ;;
    dark)   restart -t 2000 -g 40; echo dark > "$STATE" ;;
    set)
        if pgrep -x hyprsunset >/dev/null; then
            hyprctl hyprsunset temperature "$2" >/dev/null
            hyprctl hyprsunset gamma "$3" >/dev/null
        else
            restart -t "$2" -g "$3"
        fi
        echo custom > "$STATE" ;;
    status)
        if ! pgrep -x hyprsunset >/dev/null; then echo off
        else cat "$STATE" 2>/dev/null || echo sunset; fi ;;
esac
pkill -RTMIN+9 waybar 2>/dev/null
exit 0
