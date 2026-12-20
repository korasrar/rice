pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// État de l'enregistrement ; le travail est fait par scripts/capture.sh
Singleton {
    id: root
    readonly property bool recording: watcher.running && confirmed
    property bool confirmed: false
    property int seconds: 0

    function run(mode) { Quickshell.execDetached([Quickshell.env("HOME") + "/scripts/capture.sh", mode]); }
    function started() { seconds = 0; confirmed = true; watcher.running = true; }

    // pidwait rend la main quand wf-recorder s'arrête, tout de suite s'il ne tourne pas.
    // Lancé aussi au démarrage : la barre retrouve un enregistrement déjà en cours.
    Process {
        id: watcher
        command: ["pidwait", "-x", "wf-recorder"]
        running: true
        onExited: root.confirmed = false
    }
    Timer { interval: 500; running: true; onTriggered: if (watcher.running) root.confirmed = true }
    Timer { interval: 1000; repeat: true; running: root.recording; onTriggered: root.seconds++ }
}
