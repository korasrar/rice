#!/usr/bin/env bash
# Réglages GTK et curseur, appliqués à chaque démarrage de Hyprland.

CURSOR=catppuccin-latte-pink-cursors
set_ui() { gsettings set org.gnome.desktop.interface "$1" "$2"; }

set_ui color-scheme prefer-dark
set_ui accent-color pink
# Sans adw-gtk3, GTK3 retomberait sur son thème clair
if [ -d /usr/share/themes/adw-gtk3-dark ]; then
    set_ui gtk-theme adw-gtk3-dark
else
    set_ui gtk-theme Adwaita-dark
fi

if [ -d "$HOME/.icons/$CURSOR" ]; then
    set_ui cursor-theme "$CURSOR"
    set_ui cursor-size 24
    hyprctl setcursor "$CURSOR" 24 >/dev/null
fi
