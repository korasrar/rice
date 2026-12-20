pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick

// Spectre audio, de 0 à 1 par bande
Singleton {
    id: root
    property var values: []
    // Rien à calculer sans musique ; sur batterie, seulement quand le lecteur est déplié
    readonly property bool wanted: (Media.player?.isPlaying ?? false) && (!UPower.onBattery || Panels.kind === "media")
    onWantedChanged: if (!wanted) values = []

    Process {
        running: root.wanted
        command: ["sh", "-c", 'command -v cava >/dev/null && exec cava -p "$1"', "_", Quickshell.shellPath("cava.conf")]
        stdout: SplitParser {
            onRead: line => { if (root.wanted) root.values = line.split(";").filter(v => v !== "").map(v => v / 100); }
        }
    }
}
