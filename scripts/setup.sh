#!/usr/bin/env bash
# Partie du rice qui demande les droits administrateur : paquets et écran de connexion ly.
# À lancer dans un terminal, sans sudo : ~/scripts/setup.sh   (relançable sans risque)
set -euo pipefail
[ "$EUID" -ne 0 ] || { echo "Lance ce script sans sudo." >&2; exit 1; }

LY=/etc/ly/config.ini
PACKAGES=(cliphist cava wf-recorder adw-gtk-theme)

echo "== Paquets"
sudo pacman -S --needed "${PACKAGES[@]}"

if [ -f "$LY" ]; then
    echo "== ly"
    tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
    cp "$LY" "$tmp"
    # Remplace la clé si elle existe, sinon l'ajoute
    set_key() {
        if grep -qE "^$1 *=" "$tmp"; then sed -i -E "s|^$1 *=.*|$1 = $2|" "$tmp"; else echo "$1 = $2" >> "$tmp"; fi
    }
    # Numéros de couleur de la console : 2 rouge, 6 rose, 7 gris, 8 blanc
    set_key full_color false
    set_key start_cmd /etc/ly/rice-startup.sh
    set_key bg 0x00000000
    set_key fg 0x00000008
    set_key border_fg 0x00000006
    set_key error_bg 0x00000000
    set_key error_fg 0x01000002
    set_key asterisk '*'
    set_key clock '%a %d %b  %H:%M'
    set_key hide_version_string true
    set_key lang fr

    [ -f "$LY.avant-rice" ] || sudo cp -p "$LY" "$LY.avant-rice"
    sudo install -m 755 "$HOME/.config/rice/ly-startup.sh" /etc/ly/rice-startup.sh
    sudo install -m 644 "$tmp" "$LY"
    echo "Config d'origine gardée dans $LY.avant-rice"
fi

"$HOME/scripts/theme.sh"
echo "Terminé. Déconnecte-toi puis reconnecte-toi pour tout appliquer."
