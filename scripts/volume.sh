#!/usr/bin/env bash
# Change le volume et affiche une notification avec barre de progression.
# Usage : volume.sh up|down|mute|micmute

SINK=@DEFAULT_AUDIO_SINK@
SOURCE=@DEFAULT_AUDIO_SOURCE@

case "$1" in
    up)      wpctl set-volume -l 1 "$SINK" 5%+ ;;
    down)    wpctl set-volume "$SINK" 5%- ;;
    mute)    wpctl set-mute "$SINK" toggle ;;
    micmute) wpctl set-mute "$SOURCE" toggle ;;
    *) echo "usage: $0 up|down|mute|micmute" >&2; exit 1 ;;
esac

if [ "$1" = micmute ]; then
    if wpctl get-volume "$SOURCE" | grep -q MUTED; then
        notify-send -e -a volume -h string:x-dunst-stack-tag:mic "󰍭  Micro" "coupé (˘･_･˘)"
    else
        notify-send -e -a volume -h string:x-dunst-stack-tag:mic "󰍬  Micro" "activé ♪"
    fi
    exit 0
fi

out=$(wpctl get-volume "$SINK")
vol=$(awk '{printf "%d", $2 * 100 + 0.5}' <<<"$out")

if grep -q MUTED <<<"$out"; then
    icon="󰝟"; text="muet (´-ω-\`)"
elif [ "$vol" -ge 70 ]; then
    icon="󰕾"; text="${vol}% ♪♪"
elif [ "$vol" -ge 30 ]; then
    icon="󰖀"; text="${vol}% ♪"
else
    icon="󰕿"; text="${vol}%"
fi

notify-send -e -a volume -t 1500 \
    -h string:x-dunst-stack-tag:volume \
    -h int:value:"$vol" \
    "$icon  Volume" "$text"
