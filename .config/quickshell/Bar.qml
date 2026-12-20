import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: win
    readonly property string name: screen?.name ?? ""

    anchors { left: true; right: true; top: true }
    // Hauteur fixe pour laisser les îlots grandir ; le masque laisse passer les clics ailleurs
    implicitHeight: 940
    exclusiveZone: Theme.barHeight + Theme.margin
    color: "transparent"
    // Clavier nécessaire pour Échap et le mot de passe Wi-Fi
    WlrLayershell.keyboardFocus: right.controls ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: Region {
        item: left
        Region { item: center }
        Region { item: right }
    }

    HyprlandFocusGrab {
        windows: [win]
        active: center.expanded || right.controls
        onCleared: Panels.close()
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
            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                icon: "\uf009"
                onClicked: Panels.toggle("overview", win.name)
            }
            Workspaces { monitor: Hyprland.monitorFor(win.screen) }
            Audio {}
            Tray { height: parent.height }
        }
    }

    MediaIsland {
        id: center
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: Theme.margin }
        wanted: Panels.isOpen("media", win.name)
        onToggled: Panels.toggle("media", win.name)
    }

    StatusIsland {
        id: right
        controls: Panels.isOpen("controls", win.name)
        onToggled: Panels.toggle("controls", win.name)
        anchors { right: parent.right; top: parent.top; rightMargin: Theme.margin; topMargin: Theme.margin }
    }
}
