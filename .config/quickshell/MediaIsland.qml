import Quickshell.Hyprland
import Quickshell.Services.Mpris
import QtQuick

Island {
    id: root
    property bool wanted: false
    signal toggled

    readonly property MprisPlayer player: Media.player
    readonly property bool expanded: wanted && player !== null
    readonly property string idleTitle: Hyprland.activeToplevel?.title || "Bureau"

    width: expanded ? 460 : player ? Math.min(460, compact.implicitWidth + 20) : Math.min(460, idle.implicitWidth + 28)
    height: expanded ? card.implicitHeight + 28 : Theme.barHeight
    clip: true

    Behavior on width { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutQuint } }
    Behavior on height { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutQuint } }

    MouseArea {
        anchors.fill: parent
        enabled: root.player !== null
        onClicked: root.toggled()
    }

    Visualizer {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 1 }
        height: root.expanded ? 90 : Theme.barHeight - 4
        visible: root.player !== null
        Behavior on height { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutQuint } }
    }

    Label {
        id: idle
        visible: !root.player
        anchors.centerIn: parent
        width: Math.min(implicitWidth, 432)
        text: root.idleTitle
        color: Theme.dim
    }

    // --- Vue compacte ---
    Row {
        id: compact
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        height: Theme.barHeight
        spacing: 8
        visible: opacity > 0
        opacity: root.player && !root.expanded ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }

        Cover { size: 20; anchors.verticalCenter: parent.verticalCenter }
        Label {
            width: Math.min(implicitWidth, 320)
            anchors.verticalCenter: parent.verticalCenter
            text: [root.player?.trackTitle || root.player?.identity, root.player?.trackArtist].filter(s => s).join(" · ")
        }
        Controls { anchors.verticalCenter: parent.verticalCenter; player: root.player }
    }
    Rectangle {
        anchors.left: parent.left
        y: Theme.barHeight - height
        visible: compact.visible
        opacity: compact.opacity
        width: parent.width * Media.progress
        height: 2
        color: Theme.accent
    }

    // --- Vue étendue ---
    Column {
        id: card
        width: 432
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 14 }
        spacing: 12
        visible: opacity > 0
        opacity: root.expanded ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 200 } }

        Row {
            spacing: 14
            Cover { id: art; size: 104 }
            Column {
                width: card.width - art.width - 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Label {
                    width: parent.width
                    text: root.player?.trackTitle || root.player?.identity || ""
                    font.pixelSize: 16
                    font.bold: true
                }
                Label {
                    width: parent.width
                    visible: text !== ""
                    text: [root.player?.trackArtist, root.player?.trackAlbum].filter(s => s).join(" · ")
                    color: Theme.dim
                }
                Item { width: 1; height: 4 }
                Controls { player: root.player; big: true }
            }
        }

        // Progression, cliquable si le lecteur le permet
        Item {
            width: parent.width
            height: 26
            visible: (root.player?.lengthSupported ?? false) && root.player.length > 0
            Rectangle {
                id: track
                width: parent.width
                height: 4
                y: 4
                radius: Theme.radius
                color: Theme.border
                Rectangle {
                    width: parent.width * Media.progress
                    height: parent.height
                    radius: parent.radius
                    color: Theme.accent
                }
            }
            MouseArea {
                width: parent.width
                height: 12
                enabled: root.player?.canSeek ?? false
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: e => root.player.position = Math.max(0, Math.min(1, e.x / width)) * root.player.length
            }
            Label { anchors { left: parent.left; bottom: parent.bottom } font.pixelSize: 11; color: Theme.dim; text: Media.time(root.player?.position ?? 0) }
            Label { anchors { right: parent.right; bottom: parent.bottom } font.pixelSize: 11; color: Theme.dim; text: Media.time(root.player?.length ?? 0) }
        }

        LyricsView {
            width: parent.width
            visible: Lyrics.lines.length > 0
        }

        // Choix du lecteur
        Flow {
            width: parent.width
            spacing: 6
            visible: Media.players.length > 1
            Repeater {
                model: Media.players
                Rectangle {
                    id: chip
                    required property MprisPlayer modelData
                    readonly property bool current: modelData === root.player
                    width: name.width + 16
                    height: 22
                    radius: Theme.radius
                    color: current ? Theme.text : Theme.raised
                    Label {
                        id: name
                        anchors.centerIn: parent
                        width: Math.min(implicitWidth, 180)
                        text: chip.modelData.identity
                        font.pixelSize: 11
                        color: chip.current ? Theme.bg : Theme.text
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Media.chosen = chip.modelData
                    }
                }
            }
        }
    }
}
