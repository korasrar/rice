import Quickshell
import Quickshell.Hyprland
import QtQuick

PanelWindow {
    id: win
    property bool mediaOpen: false
    signal mediaToggled
    signal mediaClosed

    anchors { left: true; right: true; top: true }
    // Hauteur fixe pour laisser les îlots grandir ; le masque laisse passer les clics ailleurs
    implicitHeight: 340
    exclusiveZone: Theme.barHeight + Theme.margin
    color: "transparent"
    mask: Region {
        item: left
        Region { item: center }
        Region { item: right }
    }

    HyprlandFocusGrab {
        windows: [win]
        active: center.expanded
        onCleared: win.mediaClosed()
    }

    Island {
        id: left
        anchors { left: parent.left; top: parent.top; leftMargin: Theme.margin; topMargin: Theme.margin }
        width: leftRow.implicitWidth + 24
        height: Theme.barHeight
        Row {
            id: leftRow
            anchors.centerIn: parent
            height: parent.height
            spacing: 14
            Workspaces { monitor: Hyprland.monitorFor(win.screen) }
            Audio {}
            Tray { height: parent.height }
        }
    }

    MediaIsland {
        id: center
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: Theme.margin }
        wanted: win.mediaOpen
        onToggled: win.mediaToggled()
    }

    StatusIsland {
        id: right
        anchors { right: parent.right; top: parent.top; rightMargin: Theme.margin; topMargin: Theme.margin }
    }
}
