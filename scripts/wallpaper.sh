#!/usr/bin/env bash
# Fond d'écran avec awww. Sans argument : démarre le démon et remet le dernier choix.
# Usage : wallpaper.sh [image]
set -uo pipefail

STATE="$HOME/.config/rice/wallpaper" # chemin relatif à ~
DEFAULT="Pictures/wallpaper/fluttershy_wallpaper_1.png"

if ! awww query >/dev/null 2>&1; then
    setsid -f awww-daemon --no-cache >/dev/null 2>&1
    for _ in $(seq 50); do awww query >/dev/null 2>&1 && break; sleep 0.1; done
fi

if [ $# -ge 1 ]; then
    image=$(realpath -- "$1")
    [ -f "$image" ] || { echo "Introuvable : $1" >&2; exit 1; }
    awww img "$image" --transition-type grow --transition-pos center --transition-duration 1.2 --transition-fps 144 || exit 1
    mkdir -p "${STATE%/*}"
    echo "${image#"$HOME"/}" > "$STATE"
else
    image=$(cat "$STATE" 2>/dev/null || echo "$DEFAULT")
    [[ "$image" == /* ]] || image="$HOME/$image"
    [ -f "$image" ] || image="$HOME/$DEFAULT"
    awww img "$image" --transition-type none
fi
