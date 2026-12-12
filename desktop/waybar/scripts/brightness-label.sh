#!/usr/bin/env bash
# Waybar label: sun icon + screen brightness percent.
pct=$(brightnessctl -m 2>/dev/null | cut -d, -f4 | tr -d %)
printf '\U000f00df  %s%%\n' "${pct:-?}"
