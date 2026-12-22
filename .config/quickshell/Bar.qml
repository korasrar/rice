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
    WlrLayershell.keyboardFocus: right.controls || left.dev ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: Region {
        item: left
        Region { item: center }
        Region { item: right }
    }

    HyprlandFocusGrab {
        windows: [win]
        active: center.expanded || right.controls || left.dev
        onCleared: Panels.close()
    }

    Island {
        id: left
        anchors { left: parent.left; top: parent.top; leftMargin: Theme.margin; topMargin: Theme.margin }
        readonly property bool dev: Panels.isOpen("dev", win.name)
        width: Math.max(leftRow.implicitWidth + 24, dev ? 388 : 0)
        height: Theme.barHeight + (dev && devPanel.item ? devPanel.item.implicitHeight + 24 : 0)
        clip: true
        Behavior on width { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutQuint } }
        Behavior on height { NumberAnimation { duration: 340; easing.type: Easing.OutQuint } }
        Row {
            id: leftRow
            anchors { left: parent.left; leftMargin: 12; top: parent.top }
            height: Theme.barHeight
            spacing: 14
            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                icon: "\uf009"
                onClicked: Panels.toggle("overview", win.name)
            }
            // Projets : rose si une CI ou un conteneur est en erreur
            StatusItem {
                icon: "\uf121"
                alert: Dev.alert
                onClicked: Panels.toggle("dev", win.name)
            }
            Workspaces { monitor: Hyprland.monitorFor(win.screen) }
            Audio {}
            Tray { height: parent.height }
        }
        Loader {
            id: devPanel
            active: left.dev || opacity > 0
            focus: left.dev
            width: 360
            anchors.horizontalCenter: parent.horizontalCenter
            y: Theme.barHeight + (left.dev ? 10 : -6)
            opacity: left.dev ? 1 : 0
            sourceComponent: DevPanel {}
            Behavior on y { NumberAnimation { duration: 340; easing.type: Easing.OutQuint } }
            Behavior on opacity { NumberAnimation { duration: 180 } }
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
