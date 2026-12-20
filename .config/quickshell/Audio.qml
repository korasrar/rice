import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

Row {
    spacing: 14
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property list<string> mixer: ["flatpak", "run", "com.saivert.pwvucontrol"]

    function step(node, dir) {
        if (node?.audio) node.audio.volume = Math.max(0, Math.min(1, node.audio.volume + dir * 0.05));
    }
    function percent(node) { return Math.round((node?.audio?.volume ?? 0) * 100) + "%"; }

    // Sans tracker, PipeWire n'expose pas le volume
    PwObjectTracker { objects: [sink, source].filter(n => n) }

    StatusItem {
        muted: sink?.audio?.muted ?? false
        icon: muted ? "\ueee8" : (sink?.audio?.volume ?? 0) < 0.5 ? "\uf027" : "\uf028"
        text: percent(sink)
        visible: sink !== null
        onClicked: Quickshell.execDetached(mixer)
        onRightClicked: if (sink?.audio) sink.audio.muted = !sink.audio.muted
        onScrolled: d => step(sink, d)
    }
    StatusItem {
        muted: source?.audio?.muted ?? false
        icon: muted ? "\uf131" : "\uf130"
        text: percent(source)
        visible: source !== null
        onClicked: Quickshell.execDetached(mixer)
        onRightClicked: if (source?.audio) source.audio.muted = !source.audio.muted
        onScrolled: d => step(source, d)
    }
}
