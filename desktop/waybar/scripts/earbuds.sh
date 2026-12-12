#!/usr/bin/env bash
# Connect to the WF-1000XM6 earbuds, or disconnect them if already connected.
# Shows the result as a Hyprland notification (no notification daemon needed).

MAC="58:18:62:CF:4B:2F"
NAME="WF-1000XM6"

# hyprctl notify <icon> <ms> <color> <text>   icons: 1=info 2=hint 3=error 5=ok
notify() { hyprctl notify "$1" 3000 "rgb(e6e6e6)" "$2" >/dev/null; }

# Make sure the adapter is on (rfkill unblock + power on).
if ! bluetoothctl show | grep -q 'Powered: yes'; then
    rfkill unblock bluetooth
    bluetoothctl power on >/dev/null
    sleep 1
fi

if bluetoothctl info "$MAC" | grep -q 'Connected: yes'; then
    bluetoothctl disconnect "$MAC" >/dev/null && notify 1 "$NAME disconnected"
    exit 0
fi

notify 1 "Connecting to $NAME…"
if timeout 15 bluetoothctl connect "$MAC" | grep -q 'Connection successful'; then
    notify 5 "$NAME connected"
else
    notify 3 "Couldn't connect to $NAME (case open? in range?)"
    exit 1
fi
