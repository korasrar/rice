import Quickshell.Services.Mpris
import QtQuick

Row {
    id: root
    property MprisPlayer player
    property bool big: false
    readonly property int size: big ? 34 : 22
    spacing: big ? 8 : 2

    IconButton {
        width: root.size; height: root.size
        icon: "\uf048"
        enabled: root.player?.canGoPrevious ?? false
        onClicked: root.player.previous()
    }
    IconButton {
        width: root.size; height: root.size
        primary: true
        icon: root.player?.isPlaying ? "\uf04c" : "\uf04b"
        enabled: root.player?.canTogglePlaying ?? false
        onClicked: root.player.togglePlaying()
    }
    IconButton {
        width: root.size; height: root.size
        icon: "\uf051"
        enabled: root.player?.canGoNext ?? false
        onClicked: root.player.next()
    }
}
