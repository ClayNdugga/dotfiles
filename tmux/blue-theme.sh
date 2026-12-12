#!/usr/bin/env bash
# Recolor the tmux-gruvbox theme with blues from the wallpaper (fa.jpg).
#
# Runs the plugin's own theme code with a different palette, so the layout,
# separators and formats are exactly gruvbox's. Only the colors change.
# Run from tmux.conf after tpm.

GRUVBOX="${HOME}/.config/tmux/plugins/tmux-gruvbox/src"
[ -d "$GRUVBOX" ] || exit 0

declare -a TMUX_CMDS
source "${GRUVBOX}/helper_methods.sh"
source "${GRUVBOX}/tmux_utils.sh"
source "${GRUVBOX}/palette_gruvbox_dark.sh"

# Gruvbox's yellow accent -> wallpaper sky blue
col_yellow2="#3d8fe8"
# Warm grey backgrounds -> cool navy greys
col_bg="#141a26"
col_bg1="#1c2433"
col_bg2="#2a3447"
col_bg3="#3a475e"
# Warm beige text -> cool light text
col_fg1="#dbe4f0"
col_fg2="#bccadb"
col_fg3="#9fcdf5"
col_fg4="#8b95a7"
col_blue2="#3d8fe8"

source "${GRUVBOX}/theme_gruvbox_dark.sh"

theme_set_dark \
  "$(tmux_get_option @tmux-gruvbox-left-status-a '#S')" \
  "$(tmux_get_option @tmux-gruvbox-right-status-x '%Y-%m-%d')" \
  "$(tmux_get_option @tmux-gruvbox-right-status-y '%H:%M')" \
  "$(tmux_get_option @tmux-gruvbox-right-status-z '#h')" \
  "$(tmux_get_option @tmux-gruvbox-statusbar-alpha 'false')"

tmux "${TMUX_CMDS[@]}"
