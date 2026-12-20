import Quickshell.Bluetooth
import QtQuick

Flickable {
    id: root
    property BluetoothAdapter adapter
    // Les appareils sans nom ne s'affichent que par leur adresse : inutiles ici
    readonly property var devices: [...(adapter?.devices.values ?? [])]
        .filter(d => d.deviceName !== "")
        .sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))

    height: Math.min(contentHeight, 160)
    contentHeight: list.implicitHeight
    clip: true

    // Recherche active seulement quand la liste est visible
    Component.onCompleted: if (adapter) adapter.discovering = true
    Component.onDestruction: if (adapter) adapter.discovering = false

    Column {
        id: list
        width: parent.width
        Label {
            visible: root.devices.length === 0
            height: 28
            text: "Recherche d'appareils..."
            color: Theme.dim
        }
        Repeater {
            model: root.devices
            Rectangle {
                id: entry
                required property BluetoothDevice modelData
                readonly property bool busy: modelData.pairing || modelData.state === BluetoothDeviceState.Connecting
                    || modelData.state === BluetoothDeviceState.Disconnecting
                property bool asked: false
                width: list.width
                height: 28
                radius: Theme.radius
                color: area.containsMouse ? Theme.raised : "transparent"
                Label {
                    anchors { left: parent.left; leftMargin: 8; right: state.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    text: entry.modelData.name
                    font.pixelSize: 12
                    font.bold: entry.modelData.connected
                }
                Label {
                    id: state
                    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    font.pixelSize: 11
                    color: entry.modelData.connected ? Theme.accent : Theme.dim
                    text: entry.busy ? "..." : entry.modelData.connected
                        ? "connecté" + (entry.modelData.batteryAvailable ? "  " + Math.round(entry.modelData.battery * 100) + "%" : "")
                        : entry.modelData.paired ? "enregistré" : "appairer"
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: !entry.busy
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const d = entry.modelData;
                        if (d.connected) d.disconnect();
                        else if (d.paired) d.connect();
                        else { entry.asked = true; d.pair(); }
                    }
                }
                Connections {
                    target: entry.modelData
                    function onPairedChanged() {
                        if (!entry.asked || !entry.modelData.paired) return;
                        entry.asked = false;
                        entry.modelData.trusted = true; // reconnexion automatique
                        entry.modelData.connect();
                    }
                }
            }
        }
    }
}
