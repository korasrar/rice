import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: win
    property bool replying: false

    readonly property ShellScreen target: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    screen: target
    // Cachée si le panneau est ouvert : il montre déjà l'historique
    visible: Notifs.popups.length > 0 && !Panels.isOpen("controls", target?.name ?? "")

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

    // Somme des hauteurs réelles au-dessus d'une carte (null : toute la pile)
    function offsetOf(entry) {
        let y = 0;
        for (const e of Notifs.popups) {
            if (e === entry) break;
            if (e.popup) y += e.cardHeight + 8;
        }
        return y;
    }

    Item {
        id: area
        width: parent.width
        height: Math.min(win.offsetOf(null), win.height)

        Repeater {
            model: ScriptModel { values: Notifs.popups }
            NotifCard {
                id: card
                required property var modelData
                readonly property bool shown: modelData?.popup ?? false
                property bool placed: false // pas de glissement vertical à l'arrivée

                width: area.width
                entry: modelData
                y: win.offsetOf(modelData)
                x: placed && shown ? 0 : 80
                opacity: placed && shown ? 1 : 0
                enabled: shown
                Component.onCompleted: placed = true
                Behavior on x { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutQuint } }
                Behavior on opacity { NumberAnimation { duration: 180 } }
                Behavior on y { enabled: card.opacity === 1; NumberAnimation { duration: 200; easing.type: Easing.OutQuint } }

                Binding { target: card.modelData; property: "cardHeight"; value: card.height }
                onReplyingChanged: win.replying = replying
                Component.onDestruction: if (replying) win.replying = false
            }
        }
    }
}
