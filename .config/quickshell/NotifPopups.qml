import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: win
    property bool replying: false
    readonly property bool wanted: Notifs.popups.length > 0

    readonly property ShellScreen target: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    screen: target
    // Reste affichée le temps de l'animation de sortie ; le panneau montre déjà l'historique
    visible: (wanted || linger.running) && !Panels.isOpen("controls", target?.name ?? "")
    onWantedChanged: if (!wanted) linger.restart()
    Timer { id: linger; interval: 300 }

    anchors { top: true; right: true }
    margins { top: Theme.margin; right: Theme.margin }
    implicitWidth: 360
    implicitHeight: 900
    exclusiveZone: 0
    color: "transparent"
    mask: Region { item: area }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-notifications"
    // Le clavier n'est pris que pour écrire une réponse
    WlrLayershell.keyboardFocus: replying ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Item {
        id: area
        width: parent.width
        height: Math.min(list.contentHeight, parent.height)
    }
    ListView {
        id: list
        anchors.fill: parent
        interactive: false
        spacing: 8
        model: ScriptModel { values: Notifs.popups }
        delegate: NotifCard {
            required property var modelData
            width: list.width
            entry: modelData
            onReplyingChanged: win.replying = replying
            Component.onDestruction: if (replying) win.replying = false
        }
        add: Transition {
            NumberAnimation { property: "x"; from: 80; to: 0; duration: Theme.anim; easing.type: Easing.OutQuint }
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 160 }
        }
        remove: Transition {
            NumberAnimation { property: "x"; to: 80; duration: 200; easing.type: Easing.InQuad }
            NumberAnimation { property: "opacity"; to: 0; duration: 200 }
        }
        removeDisplaced: Transition {
            NumberAnimation { property: "y"; duration: Theme.anim; easing.type: Easing.OutQuint }
        }
        // Pas d'animation de y à l'arrivée : la nouvelle carte peut encore changer de hauteur
        addDisplaced: Transition {
            NumberAnimation { property: "x"; to: 0; duration: 120 }
            NumberAnimation { property: "opacity"; to: 1; duration: 120 }
        }
    }
}
