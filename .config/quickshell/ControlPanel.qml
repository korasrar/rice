import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Pipewire
import QtQuick

Column {
    id: root
    width: 360
    spacing: 12
    focus: true
    Keys.onEscapePressed: Panels.close()

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property var streams: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioOutStream)
    readonly property WifiDevice wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property BluetoothAdapter bluetooth: Bluetooth.defaultAdapter
    readonly property string lockScript: Quickshell.env("HOME") + "/scripts/lock.sh"
    readonly property real tileWidth: (width - 8) / 2

    property string list: "" // liste dépliée : "wifi" ou "bluetooth"
    property real brightness: -1 // -1 : pas de rétroéclairage
    property string armed: ""    // action d'alimentation en attente de confirmation

    PwObjectTracker { objects: [root.sink, root.source, ...root.streams].filter(n => n) }

    // --- Luminosité (même courbe que les touches du clavier) ---
    Process {
        id: readBrightness
        command: ["brightnessctl", "-c", "backlight", "-e4", "-m"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const p = parseInt(text.split(",")[3]);
                if (!isNaN(p) && !light.busy) root.brightness = p / 100;
            }
        }
    }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: readBrightness.running = true }
    // Regroupe les mouvements du curseur en une écriture toutes les 40 ms
    Timer {
        id: light
        readonly property bool busy: running
        interval: 40
        onTriggered: Quickshell.execDetached(["brightnessctl", "-q", "-c", "backlight", "-e4", "-n2", "set", Math.round(root.brightness * 100) + "%"])
    }

    // Ouvrir le panneau vaut lecture
    Component.onCompleted: Notifs.unread = 0

    Flow {
        width: parent.width
        spacing: 8
        Tile {
            width: root.tileWidth
            icon: "\uf1eb"
            title: "Wi-Fi"
            subtitle: !Networking.wifiEnabled ? "désactivé" : root.wifi?.networks.values.find(n => n.connected)?.name ?? "non connecté"
            active: Networking.wifiEnabled
            expandable: Networking.wifiEnabled && root.wifi !== null
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
            onExpandClicked: root.list = root.list === "wifi" ? "" : "wifi"
        }
        Tile {
            width: root.tileWidth
            icon: Notifs.dnd ? "\uf1f6" : "\uf0f3"
            title: "Ne pas déranger"
            subtitle: Notifs.dnd ? "activé" : "désactivé"
            active: Notifs.dnd
            onClicked: Notifs.dnd = !Notifs.dnd
        }
        Tile {
            width: root.tileWidth
            visible: root.bluetooth !== null
            icon: "\uf293"
            title: "Bluetooth"
            subtitle: root.bluetooth?.devices.values.find(d => d.connected)?.name ?? (root.bluetooth?.enabled ? "activé" : "désactivé")
            active: root.bluetooth?.enabled ?? false
            expandable: root.bluetooth?.enabled ?? false
            onClicked: root.bluetooth.enabled = !root.bluetooth.enabled
            onExpandClicked: root.list = root.list === "bluetooth" ? "" : "bluetooth"
        }
    }

    Loader {
        width: parent.width
        active: root.list === "wifi" && Networking.wifiEnabled && root.wifi !== null
        visible: active
        sourceComponent: WifiList { device: root.wifi }
    }
    Loader {
        width: parent.width
        active: root.list === "bluetooth" && (root.bluetooth?.enabled ?? false)
        visible: active
        sourceComponent: BluetoothList { adapter: root.bluetooth }
    }

    Column {
        width: parent.width
        spacing: 8
        Level {
            width: parent.width
            visible: root.sink?.audio ?? false
            muted: root.sink?.audio?.muted ?? false
            icon: muted ? "\ueee8" : "\uf028"
            value: root.sink?.audio?.volume ?? 0
            onMoved: v => root.sink.audio.volume = v
            onIconClicked: root.sink.audio.muted = !root.sink.audio.muted
        }
        Level {
            width: parent.width
            visible: root.source?.audio ?? false
            muted: root.source?.audio?.muted ?? false
            icon: muted ? "\uf131" : "\uf130"
            value: root.source?.audio?.volume ?? 0
            onMoved: v => root.source.audio.volume = v
            onIconClicked: root.source.audio.muted = !root.source.audio.muted
        }
        Level {
            width: parent.width
            visible: root.brightness >= 0
            icon: "\uf185"
            value: root.brightness
            // Jamais 0 : l'écran deviendrait noir
            onMoved: v => { root.brightness = Math.max(0.05, v); light.start(); }
        }
    }

    Rectangle { width: parent.width; height: 1; color: Theme.border; visible: apps.visible }

    // --- Volume par application ---
    Flickable {
        id: apps
        visible: root.streams.length > 0
        width: parent.width
        height: Math.min(contentHeight, 120)
        contentHeight: appList.implicitHeight
        clip: true
        Column {
            id: appList
            width: parent.width
            spacing: 8
            Repeater {
                model: root.streams
                Level {
                    required property PwNode modelData
                    width: appList.width
                    icon: muted ? "\ueee8" : "\uf001"
                    label: modelData.properties["application.name"] || modelData.description || modelData.name
                    muted: modelData.audio?.muted ?? false
                    value: modelData.audio?.volume ?? 0
                    onMoved: v => { if (modelData.audio) modelData.audio.volume = v; }
                    onIconClicked: if (modelData.audio) modelData.audio.muted = !modelData.audio.muted
                }
            }
        }
    }

    Rectangle { width: parent.width; height: 1; color: Theme.border }

    // --- Historique des notifications ---
    Item {
        width: parent.width
        height: 24
        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: Notifs.history.length > 0 ? "Notifications" : "Aucune notification"
            font.pixelSize: 12
            color: Notifs.history.length > 0 ? Theme.text : Theme.dim
        }
        NotifButton {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            visible: Notifs.history.length > 0
            text: "Tout effacer"
            onClicked: Notifs.clear()
        }
    }
    ListView {
        visible: count > 0
        width: parent.width
        height: Math.min(contentHeight, 220)
        spacing: 6
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: Notifs.history }
        delegate: NotifCard {
            required property var modelData
            width: ListView.view.width
            entry: modelData
            inHistory: true
        }
    }

    Rectangle { width: parent.width; height: 1; color: Theme.border }

    // --- Alimentation : premier clic arme, second clic confirme ---
    Timer { id: disarm; interval: 3000; onTriggered: root.armed = "" }
    Row {
        width: parent.width
        spacing: 8
        Repeater {
            model: [
                { id: "lock", icon: "\uf023", label: "Verrou" },
                { id: "suspend", icon: "\uf186", label: "Veille" },
                { id: "logout", icon: "\uf2f5", label: "Quitter" },
                { id: "reboot", icon: "\uf021", label: "Relancer" },
                { id: "poweroff", icon: "\uf011", label: "Éteindre" }
            ]
            Rectangle {
                id: power
                required property var modelData
                readonly property bool armed: root.armed === modelData.id
                width: (root.width - 32) / 5
                height: 44
                radius: Theme.radius
                color: armed ? Theme.accent : powerArea.containsMouse ? Theme.border : Theme.raised
                Behavior on color { ColorAnimation { duration: 120 } }
                Column {
                    anchors.centerIn: parent
                    spacing: 2
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: power.modelData.icon; color: power.armed ? Theme.bg : Theme.text }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: power.armed ? "Confirmer" : power.modelData.label; font.pixelSize: 11; font.bold: power.armed; color: power.armed ? Theme.bg : Theme.dim }
                }
                MouseArea {
                    id: powerArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (power.modelData.id === "lock") {
                            Panels.close();
                            Quickshell.execDetached([root.lockScript]);
                            return;
                        }
                        if (!power.armed) {
                            root.armed = power.modelData.id;
                            disarm.restart();
                            return;
                        }
                        root.armed = "";
                        Panels.close();
                        if (power.modelData.id === "logout") Hyprland.dispatch(Hyprland.usingLua ? "hl.dsp.exit()" : "exit");
                        else if (power.modelData.id === "suspend") Quickshell.execDetached([root.lockScript, "suspend"]);
                        else Quickshell.execDetached(["systemctl", power.modelData.id]);
                    }
                }
            }
        }
    }
}
