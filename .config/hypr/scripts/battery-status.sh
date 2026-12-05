#!/bin/bash
BAT="/sys/class/power_supply/BAT0"
if [ ! -d "$BAT" ]; then
    echo "󰁹 N/A"
    exit 0
fi

cap=$(cat "$BAT/capacity" 2>/dev/null || echo "0")
status=$(cat "$BAT/status" 2>/dev/null || echo "Unknown")

if [ "$status" = "Charging" ]; then
    echo "󰂄 $cap%"
else
    if [ "$cap" -ge 90 ]; then icon="󰁹"
    elif [ "$cap" -ge 75 ]; then icon="󰂂"
    elif [ "$cap" -ge 60 ]; then icon="󰂀"
    elif [ "$cap" -ge 45 ]; then icon="󰁾"
    elif [ "$cap" -ge 30 ]; then icon="󰁽"
    elif [ "$cap" -ge 15 ]; then icon="󰁼"
    else icon="󰁺"; fi
    echo "$icon $cap%"
fi
