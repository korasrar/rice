import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.UPower
import QtQuick

Row {
    id: root
    spacing: 16
    readonly property alias clockHovered: clockHover.hovered
    readonly property alias date: clock.date
    signal controlsClicked

    // Enregistrement en cours : un clic l'arrête
    StatusItem {
        visible: Capture.recording
        alert: true
        icon: "\uf111"
        text: Media.time(Capture.seconds)
        onClicked: Capture.run("stop")
    }

    // Réseau
    StatusItem {
        readonly property var devices: Networking.devices.values
        readonly property var wired: devices.find(d => d.type === DeviceType.Wired && d.connected)
        readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi && d.connected)
        readonly property var net: wifi?.networks.values.find(n => n.connected)
        property bool showName: false

        icon: wired ? String.fromCodePoint(0xF0200) : "\uf1eb"
        text: wired ? "Filaire" : !wifi ? "Hors ligne" : showName ? (net?.name ?? "Wi-Fi")
            : Math.round((net?.signalStrength ?? 0) * 100) + "%"
        muted: !wired && !wifi
        onClicked: showName = !showName
    }

    // RAM
    StatusItem {
        id: ram
        icon: String.fromCodePoint(0xF035B)
        FileView {
            id: meminfo
            path: "/proc/meminfo"
            onLoaded: {
                const kb = k => Number(text().match(new RegExp(`^${k}:\\s+(\\d+)`, "m"))?.[1] ?? 0);
                const total = kb("MemTotal");
                if (total > 0) ram.text = Math.round(100 * (1 - kb("MemAvailable") / total)) + "%";
            }
        }
        Timer {
            interval: 5000
            running: true
            repeat: true
            onTriggered: meminfo.reload()
        }
    }

    // Batterie
    StatusItem {
        readonly property UPowerDevice bat: UPower.displayDevice
        readonly property real level: bat?.percentage ?? 0
        readonly property real eta: UPower.onBattery ? bat?.timeToEmpty ?? 0 : bat?.timeToFull ?? 0
        property bool showTime: false

        visible: bat?.isPresent ?? false
        icon: !UPower.onBattery ? "\uf0e7" : ["\uf244", "\uf243", "\uf242", "\uf241", "\uf240"][Math.min(4, Math.floor(level * 5))]
        text: showTime && eta > 0 ? `${Math.floor(eta / 3600)}h${String(Math.floor(eta / 60) % 60).padStart(2, "0")}`
            : Math.round(level * 100) + "%"
        alert: UPower.onBattery && level <= 0.3
        onClicked: showTime = !showTime
    }

    // Horloge
    StatusItem {
        property bool showDate: false
        text: Qt.formatDateTime(clock.date, showDate ? "dd/MM/yyyy" : "HH:mm")
        onClicked: showDate = !showDate
        HoverHandler { id: clockHover }
        SystemClock { id: clock; precision: SystemClock.Minutes }
    }

    // Panneau de contrôle
    IconButton {
        anchors.verticalCenter: parent.verticalCenter
        icon: "\uf1de"
        onClicked: root.controlsClicked()
        // Notifications non lues
        Rectangle {
            anchors { right: parent.right; top: parent.top; margins: 1 }
            visible: Notifs.unread > 0
            width: 6
            height: 6
            radius: 3
            color: Theme.accent
        }
    }
}
