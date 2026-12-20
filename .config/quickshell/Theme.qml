pragma Singleton
import Quickshell
import QtQuick

Singleton {
    readonly property color bg: "#0a0a0a"
    readonly property color raised: "#1c1c1c"
    readonly property color border: "#2e2e2e"
    readonly property color text: "#f5f5f5"
    readonly property color dim: "#7a7a7a"
    // Réservé à l'important : workspace actif, lecture, progression, alertes
    readonly property color accent: "#d895b1"

    readonly property string font: "JetBrainsMono Nerd Font Propo"
    readonly property int fontSize: 13
    readonly property int barHeight: 30
    readonly property int margin: 13
    readonly property int radius: 2
    readonly property int anim: 260
}
