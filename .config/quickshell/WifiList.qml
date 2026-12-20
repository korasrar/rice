import Quickshell.Networking
import QtQuick

Flickable {
    id: root
    property WifiDevice device
    property var asking: null // réseau dont on attend le mot de passe
    readonly property var networks: [...(device?.networks.values ?? [])]
        .filter(n => n.name !== "")
        .sort((a, b) => b.connected - a.connected || b.known - a.known || b.signalStrength - a.signalStrength)

    height: Math.min(contentHeight, 160)
    contentHeight: list.implicitHeight
    clip: true

    // Recherche active seulement quand la liste est visible
    Component.onCompleted: if (device) device.scannerEnabled = true
    Component.onDestruction: if (device) device.scannerEnabled = false

    function pick(n) {
        if (n.connected) return;
        if (n.known || n.security === WifiSecurityType.Open || n.security === WifiSecurityType.Owe) n.connect();
        else asking = asking === n ? null : n;
    }

    Column {
        id: list
        width: parent.width
        Label {
            visible: root.networks.length === 0
            height: 28
            text: "Recherche de réseaux..."
            color: Theme.dim
        }
        Repeater {
            model: root.networks
            Column {
                id: entry
                required property var modelData
                width: list.width
                Rectangle {
                    width: parent.width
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
                        text: entry.modelData.stateChanging ? "..." : entry.modelData.connected ? "connecté"
                            : (entry.modelData.known ? "enregistré  " : "") + Math.round(entry.modelData.signalStrength * 100) + "%"
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.pick(entry.modelData)
                    }
                }
                Loader {
                    width: parent.width
                    active: root.asking === entry.modelData
                    visible: active
                    sourceComponent: Item {
                        height: 34
                        function submit() {
                            if (psk.text.length < 8) return;
                            entry.modelData.connectWithPsk(psk.text);
                            root.asking = null;
                        }
                        Rectangle {
                            anchors { left: parent.left; right: ok.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                            height: 26
                            radius: Theme.radius
                            color: Theme.raised
                            border.width: 1
                            border.color: Theme.dim
                            TextInput {
                                id: psk
                                anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                                verticalAlignment: TextInput.AlignVCenter
                                echoMode: TextInput.Password
                                color: Theme.text
                                font.family: Theme.font
                                font.pixelSize: 12
                                clip: true
                                focus: true
                                Component.onCompleted: forceActiveFocus()
                                onAccepted: parent.parent.submit()
                            }
                            Label { anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter } visible: psk.text === ""; text: "Mot de passe"; font.pixelSize: 12; color: Theme.dim }
                        }
                        IconButton {
                            id: ok
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            primary: true
                            icon: "\uf00c"
                            enabled: psk.text.length >= 8
                            onClicked: parent.submit()
                        }
                    }
                }
                Connections {
                    target: entry.modelData
                    // Mot de passe refusé ou absent : on le redemande
                    function onConnectionFailed(reason) {
                        if (reason === ConnectionFailReason.NoSecrets) root.asking = entry.modelData;
                    }
                }
            }
        }
    }
}
