#!/usr/bin/env bash
# Notification dunst à chaque changement de musique sur Spotify (via MPRIS/playerctl).
# Lancé au démarrage de Hyprland. Une seule instance à la fois.

exec 9>"${XDG_RUNTIME_DIR:-/tmp}/spotify-notify.lock"
flock -n 9 || exit 0

CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/spotify-notify"
mkdir -p "$CACHE"
last=""

while true; do
    playerctl -p spotify --follow metadata \
        --format '{{mpris:trackid}}	{{title}}	{{artist}}	{{album}}	{{mpris:artUrl}}' 2>/dev/null |
    while IFS=$'\t' read -r id title artist album art; do
        [ -z "$title" ] && continue
        [ "$id" = "$last" ] && continue
        last="$id"

        # Pochette : téléchargée une fois, puis gardée en cache
        icon="spotify"
        if [[ "$art" == http* ]]; then
            file="$CACHE/${art##*/}.jpg"
            [ -s "$file" ] || curl -sfL --max-time 3 -o "$file" "$art"
            [ -s "$file" ] && icon="$file"
        fi

        body="<i>${artist}</i>"
        [ -n "$album" ] && body+="\n<span foreground='#8a6577'>${album}</span>"

        # Échappe les & des titres pour le markup Pango
        title=${title//&/&amp;}; body=${body//&/&amp;}

        notify-send -a Spotify -i "$icon" \
            -h string:x-dunst-stack-tag:spotify \
            "♪  $title" "$body"
    done
    sleep 2   # playerctl s'est arrêté : on relance
done
