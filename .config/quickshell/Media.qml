pragma Singleton
import Quickshell
import Quickshell.Services.Mpris
import QtQuick

Singleton {
    id: root
    // playerctld ne fait que refléter un autre lecteur
    readonly property var players: Mpris.players.values.filter(p => !p.dbusName.endsWith(".playerctld"))
    property MprisPlayer chosen: null
    readonly property MprisPlayer player: players.includes(chosen) ? chosen
        : players.find(p => p.isPlaying) ?? players[0] ?? null

    readonly property real progress: player && player.lengthSupported && player.length > 0
        ? Math.max(0, Math.min(1, player.position / player.length)) : 0

    function time(s) {
        s = Math.max(0, Math.floor(s));
        const h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60, sec = String(s % 60).padStart(2, "0");
        return h > 0 ? `${h}:${String(m).padStart(2, "0")}:${sec}` : `${m}:${sec}`;
    }

    // MPRIS ne notifie pas l'avancement : on force la relecture
    Timer {
        interval: 1000
        repeat: true
        running: root.player?.isPlaying ?? false
        onTriggered: root.player.positionChanged()
    }
}
