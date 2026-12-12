#!/usr/bin/env bash
# Reload the desktop after editing dotfiles.
#
#   reload.sh            reload everything
#   reload.sh waybar     reload only the named parts
#
# Parts: hyprland, waybar, hyprpaper, launcher, tmux
# hyprpaper and hyprlauncher read their config only at startup, so they are restarted.

set -u

# Start a program fully detached from this terminal.
start() { setsid -f "$@" >/dev/null 2>&1 </dev/null; }

# Stop a program and wait (up to 2s) until it has exited.
stop() {
    pkill -x "$1" || return 0
    for _ in $(seq 20); do pgrep -x "$1" >/dev/null || return 0; sleep 0.1; done
    pkill -9 -x "$1"
}

reload_hyprland() {
    echo "hyprland:  reloading config"
    hyprctl reload >/dev/null
    # Lua config errors don't make hyprctl fail; show them if there are any.
    hyprctl configerrors 2>/dev/null | grep -v '^$' || true
}

reload_waybar() {
    echo "waybar:    restarting"
    stop waybar
    start waybar
}

reload_hyprpaper() {
    echo "hyprpaper: restarting"
    stop hyprpaper
    start hyprpaper
}

reload_launcher() {
    # Next SUPER+SPACE starts a fresh instance with the new config.
    echo "launcher:  stopping (reopens with new config)"
    stop hyprlauncher
}

reload_tmux() {
    # Re-source the config in the running tmux server (if any).
    tmux list-sessions >/dev/null 2>&1 || return 0
    echo "tmux:      re-sourcing config"
    tmux source-file ~/.config/tmux/tmux.conf
}

parts=("$@")
[ ${#parts[@]} -eq 0 ] && parts=(hyprland hyprpaper waybar launcher tmux)

for p in "${parts[@]}"; do
    case "$p" in
        hyprland)  reload_hyprland ;;
        waybar)    reload_waybar ;;
        hyprpaper) reload_hyprpaper ;;
        launcher|hyprlauncher) reload_launcher ;;
        tmux)      reload_tmux ;;
        *) echo "unknown part: $p (use hyprland, waybar, hyprpaper, launcher, tmux)" >&2; exit 1 ;;
    esac
done
