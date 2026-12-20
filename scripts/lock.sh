#!/usr/bin/env bash
# Verrouille la session. Usage : lock.sh [suspend]
# Avec suspend : la veille ne part que si l'écran est bien verrouillé.

pgrep -x hyprlock >/dev/null || setsid -f hyprlock >/dev/null 2>&1
[ "$1" = suspend ] || exit 0

for _ in $(seq 50); do
    if hyprctl locked | grep -q true; then
        exec systemctl suspend
    fi
    sleep 0.1
done
notify-send -u critical "Veille annulée" "L'écran n'a pas pu être verrouillé."
exit 1
