<div align="center">

# ♡ rice ♡

*noir, blanc, et juste ce qu'il faut de rose* (˶ᵔ ᵕ ᵔ˶)

![Arch Linux](https://img.shields.io/badge/Arch_Linux-0a0a0a?style=for-the-badge&logo=archlinux&logoColor=d895b1)
![Hyprland](https://img.shields.io/badge/Hyprland-0a0a0a?style=for-the-badge&logo=hyprland&logoColor=d895b1)
![Quickshell](https://img.shields.io/badge/Quickshell-0a0a0a?style=for-the-badge&logo=qt&logoColor=d895b1)

<img src="assets/demo.gif" alt="Démo du rice" width="800">

[Aperçu](#-aperçu) · [Installation](#-installation) · [Raccourcis](#-raccourcis) · [Personnaliser](#-personnaliser) · [Sauvegarde](#-sauvegarde)

</div>

---

## ♡ Aperçu

| | |
|---|---|
| **Compositeur** | Hyprland, config en Lua |
| **Barre** | Quickshell, faite maison |
| **Notifications** | Quickshell |
| **Lanceur** | Quickshell |
| **Terminal** | kitty |
| **Verrouillage** | hyprlock, façon ly, et hypridle pour l'automatique |
| **Fond d'écran** | awww, avec Fluttershy |
| **Curseur** | [Catppuccin Latte Pink](https://github.com/catppuccin/cursors), dans `~/.icons` |
| **Police** | JetBrainsMono Nerd Font |

### La barre, en trois îlots

```
╭───────────────╮   ╭───────────────────────╮   ╭───────────────╮
│ ▬ ▪ ▫ ▫ ▫ vol │   │ ♪ titre · artiste  ⏯  │   │ net bat 14:32 │
╰───────────────╯   ╰───────────────────────╯   ╰───────────────╯
```

- **À gauche** : workspaces, volume, micro et tray. La molette règle le son, le clic droit le coupe.
- **Au centre** : le lecteur de musique, avec un visualiseur audio en fond. Un clic le déplie, avec la pochette, la progression, les paroles synchronisées et le choix du lecteur.
  Les paroles viennent de [lrclib.net](https://lrclib.net) : le titre et l'artiste y sont envoyés quand le lecteur est déplié.
- **À droite** : Wi-Fi, RAM, batterie et horloge. Passe la souris sur l'heure, un calendrier apparaît ♪

### L'overview

Tous les workspaces d'un coup, avec les fenêtres en direct. <kbd>Super</kbd> + <kbd>Tab</kbd> pour l'ouvrir.

- **Clic** : aller à la fenêtre ou au workspace
- **Glisser** : envoyer la fenêtre sur un autre workspace
- **Clic molette** : fermer la fenêtre
- **Clavier** : flèches et <kbd>Entrée</kbd>, ou directement le numéro

### Le panneau de contrôle

Wi-Fi, Bluetooth, ne pas déranger, volume (même par application), micro, luminosité et alimentation. <kbd>Super</kbd> + <kbd>A</kbd>, ou l'icône tout à droite de la barre.

### Le launcher

<kbd>Super</kbd> + <kbd>R</kbd>, puis tape : il trouve les applications, les fenêtres ouvertes, et fait les calculs. <kbd>Entrée</kbd> lance, ou copie le résultat.

### Le presse-papiers

<kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>V</kbd> : textes et images copiés. <kbd>Entrée</kbd> recopie, <kbd>Suppr</kbd> efface une ligne, et `cliphist wipe` vide tout.

### Les captures

<kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>C</kbd> : zone, fenêtre, écran, vidéo ou GIF. Tout est rangé dans `Captures`, dans ton dossier Images ou Vidéos. Pendant un enregistrement, un minuteur rose apparaît dans la barre : un clic l'arrête.

### Les notifications

- **Clic** : ouvrir
- **Clic droit** : fermer
- **Souris dessus** : elle attend

L'historique est dans le panneau de contrôle. Un point rose sur son icône signale les non lues.

### La palette

| | Couleur | Pour |
|:---:|---|---|
| ![](https://img.shields.io/badge/-0a0a0a?style=flat-square) | `#0a0a0a` | les fonds |
| ![](https://img.shields.io/badge/-f5f5f5?style=flat-square) | `#f5f5f5` | le texte |
| ![](https://img.shields.io/badge/-7a7a7a?style=flat-square) | `#7a7a7a` | le secondaire |
| ![](https://img.shields.io/badge/-d895b1?style=flat-square) | `#d895b1` | ce qui compte ♡ |

---

## ♡ Installation

> [!NOTE]
> Pensé pour Arch Linux, un clavier AZERTY et un écran de portable `eDP-1`.
> Le dépôt est privé : connecte-toi d'abord avec `gh auth login`.

**1. Les paquets**

```sh
sudo pacman -S --needed git github-cli hyprland quickshell librewolf awww hyprlock hypridle bluez kitty \
    fastfetch playerctl brightnessctl grim slurp jq ffmpeg wl-clipboard libnotify \
    networkmanager upower wireplumber flatpak nautilus ttf-jetbrains-mono-nerd
```

Et ce qui vient d'ailleurs : la police de kitty, VS Code et le mixeur audio.

```sh
yay -S --needed ttf-meslo-nerd-font-powerlevel10k visual-studio-code-bin
flatpak install flathub com.saivert.pwvucontrol
```

**2. Les configs**

```sh
gh auth setup-git
git clone --bare https://github.com/korasrar/rice.git ~/.dotfiles
git --git-dir=$HOME/.dotfiles config core.bare false
git --git-dir=$HOME/.dotfiles config status.showUntrackedFiles no
git --git-dir=$HOME/.dotfiles --work-tree=$HOME checkout
```

> [!WARNING]
> Si `checkout` refuse parce que des fichiers existent déjà, déplace-les ailleurs puis relance la commande.
> N'utilise pas `--force` : tes anciennes configs seraient écrasées.

**3. Les paquets restants et l'écran de connexion** (ly aux couleurs du rice)

```sh
~/scripts/setup.sh
```

**4. La sauvegarde automatique**

```sh
systemctl --user enable --now rice-save.timer
```

Et le Bluetooth :

```sh
sudo systemctl enable --now bluetooth
```

**5. Reconnecte-toi à Hyprland**, et voilà ! (ﾉ◕ヮ◕)ﾉ*:･ﾟ✧

<details>
<summary>Retrouver <b>tous</b> les paquets de ma machine</summary>

<br>

Les listes contiennent aussi ce qui n'a rien à voir avec le rice. Relis-les avant.

```sh
sudo pacman -S --needed - < ~/.config/rice/packages.txt
yay -S --needed - < ~/.config/rice/packages-aur.txt
```

</details>

---

## ♡ Raccourcis

| Touches | Action |
|---|---|
| <kbd>Super</kbd> + <kbd>Q</kbd> | terminal |
| <kbd>Super</kbd> + <kbd>R</kbd> | lanceur d'applications |
| <kbd>Super</kbd> + <kbd>Tab</kbd> | overview |
| <kbd>Super</kbd> + <kbd>A</kbd> | panneau de contrôle |
| <kbd>Super</kbd> + <kbd>D</kbd> | projets : git, CI, Docker, et Claude en un clic (liste dans `~/.config/dev-cockpit/projects`) |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>V</kbd> | historique du presse-papiers |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>W</kbd> | choisir le fond d'écran |
| <kbd>Super</kbd> + <kbd>Z</kbd> | Spotify dans le terminal (`spotatui`) |
| <kbd>Super</kbd> + <kbd>L</kbd> | verrouiller |
| <kbd>Super</kbd> + <kbd>N</kbd> | navigateur |
| <kbd>Super</kbd> + <kbd>E</kbd> | fichiers |
| <kbd>Super</kbd> + <kbd>T</kbd> | VS Code |
| <kbd>Super</kbd> + <kbd>P</kbd> | mixeur audio |
| <kbd>Super</kbd> + <kbd>C</kbd> | fermer la fenêtre |
| <kbd>Super</kbd> + <kbd>V</kbd> | fenêtre flottante |
| <kbd>Super</kbd> + <kbd>F</kbd> | plein écran |
| <kbd>Super</kbd> + <kbd>S</kbd> | workspace caché |
| <kbd>Super</kbd> + <kbd>1</kbd> … <kbd>0</kbd> | changer de workspace |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>1</kbd> … <kbd>0</kbd> | y envoyer la fenêtre |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>S</kbd> | capture d'une zone |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>C</kbd> | menu captures, vidéo et GIF |
| <kbd>Impr. écran</kbd> | capture de l'écran |
| <kbd>Super</kbd> + <kbd>W</kbd> | relancer la barre |
| <kbd>Super</kbd> + <kbd>M</kbd> | quitter Hyprland |

---

## ♡ Personnaliser

| Je veux changer… | C'est ici |
|---|---|
| les couleurs et tailles de la barre | `~/.config/quickshell/Theme.qml` |
| les raccourcis et animations | `~/.config/hypr/hyprland.lua` |
| le thème de LibreWolf | `~/.config/rice/librewolf/` : `chrome/` et `user.js`, à lier dans le dossier du profil (`about:support`) |
| les couleurs de `spotatui` | `~/.config/rice/spotatui-theme.yml`, à recopier dans `~/.config/spotatui/config.yml` |
| le fond d'écran | <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>W</kbd>, images dans `~/Pictures/wallpaper` |
| l'écran de verrouillage | `~/.config/hypr/hyprlock.conf` |
| les notifications | `~/.config/quickshell/NotifCard.qml` |
| les couleurs du terminal | `~/.config/kitty/current-theme.conf` |
| les applications GTK | `~/.config/gtk-4.0/gtk.css` et `~/.config/gtk-3.0/gtk.css` |
| le prompt (powerlevel10k) | `~/.p10k.zsh` |

La barre se recharge toute seule à chaque enregistrement ♡

---

## ♡ Sauvegarde

Tout est sauvegardé une fois par jour, et à la demande avec `rice` :

```sh
rice save "message"          # sauvegarder et envoyer
rice status                  # ce qui a changé
rice diff                    # le détail
rice log                     # l'historique
rice restore <fichier> [id]  # revenir en arrière
```

<div align="center">

<br>

*fait avec amour et beaucoup trop de redémarrages de la barre* ♡

</div>
