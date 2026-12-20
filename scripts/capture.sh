#!/usr/bin/env bash
# Captures et enregistrements d'écran.
# Usage : capture.sh zone|fenetre|ecran|video-zone|video-ecran|gif|stop
set -uo pipefail

PICTURES="$(xdg-user-dir PICTURES)/Captures"
VIDEOS="$(xdg-user-dir VIDEOS)/Captures"
STAMP=$(date +%Y-%m-%d_%H-%M-%S)

zone() { slurp -b 0a0a0a99 -c d895b1ff -s 00000000 -w 2 "$@"; }

windows() { # fenêtres visibles, au format attendu par slurp
    local active
    active=$(hyprctl monitors -j | jq -c '[.[].activeWorkspace.id]')
    hyprctl clients -j | jq -r --argjson w "$active" \
        '.[] | select(.workspace.id as $id | $w | index($id)) | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"'
}

monitor() { hyprctl monitors -j | jq -r '.[] | select(.focused).name'; }

notify() { # titre, fichier ; un clic ouvre le fichier
    local icon=()
    [[ "$2" == *.png ]] && icon=(-i "$2")
    if [ "$(timeout 60 notify-send -a Capture "${icon[@]}" -A default=Ouvrir "$1" "${2/#$HOME/\~}")" = default ]; then
        xdg-open "$2"
    fi
}

shot() { # arguments de grim
    local file="$PICTURES/$STAMP.png"
    mkdir -p "$PICTURES"
    grim "$@" "$file" || exit 1
    wl-copy --type image/png < "$file"
    notify "Capture copiée" "$file"
}

record() { # arguments de wf-recorder
    local file="$VIDEOS/$STAMP.mp4" sink audio=()
    if ! command -v wf-recorder >/dev/null; then
        notify-send -a Capture "Enregistrement impossible" "wf-recorder n'est pas installé : lance ~/scripts/setup.sh"
        exit 1
    fi
    if pgrep -x wf-recorder >/dev/null; then
        notify-send -a Capture "Un enregistrement est déjà en cours"
        exit 1
    fi
    mkdir -p "$VIDEOS"
    if [ -z "${GIF:-}" ] && sink=$(pactl get-default-sink 2>/dev/null); then audio=(--audio="$sink.monitor"); fi
    # H.264 exige des dimensions paires ; sans plage ni matrice explicites, les noirs sortent gris
    wf-recorder "$@" "${audio[@]}" -x yuv420p -p color_range=tv -p colorspace=bt709 \
        -F 'crop=trunc(iw/2)*2:trunc(ih/2)*2,scale=out_range=tv:out_color_matrix=bt709' -f "$file" >/dev/null 2>&1 &
    qs ipc call capture started >/dev/null 2>&1
    wait $!
    [ -s "$file" ] || { notify-send -a Capture -u critical "L'enregistrement a échoué"; exit 1; }
    if [ -n "${GIF:-}" ]; then
        local gif="${file%.mp4}.gif"
        notify-send -e -a Capture "Conversion en GIF..."
        ffmpeg -v error -y -i "$file" -vf "fps=20,scale='min(960,iw)':-2:flags=lanczos,split[a][b];[a]palettegen[p];[b][p]paletteuse" "$gif" \
            || { notify-send -a Capture -u critical "Conversion échouée" "La vidéo est gardée : $file"; exit 1; }
        rm -f "$file"
        file=$gif
    fi
    notify "Enregistrement terminé" "$file"
}

case "${1:-}" in
    zone)        g=$(zone) && shot -g "$g" ;;
    fenetre)     g=$(windows | zone -r) && shot -g "$g" ;;
    ecran)       sleep 0.3; shot -o "$(monitor)" ;; # laisse le menu disparaître
    video-zone)  g=$(zone) && record -g "$g" ;;
    video-ecran) sleep 0.3; record -o "$(monitor)" ;;
    gif)         g=$(zone) && GIF=1 record -g "$g" ;;
    stop)        pkill -INT -x wf-recorder ;;
    *)           echo "usage: $0 zone|fenetre|ecran|video-zone|video-ecran|gif|stop" >&2; exit 1 ;;
esac
