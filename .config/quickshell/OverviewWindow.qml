import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick

Rectangle {
    id: root
    property HyprlandToplevel toplevel
    property real ratio
    property real originX
    property real originY
    signal entered
    signal chosen
    signal dragStarted
    signal dragged(real x, real y)
    signal dropped

    readonly property var ipc: toplevel?.lastIpcObject ?? ({})
    property real dx: 0
    property real dy: 0
    property bool moving: false

    visible: ipc.at !== undefined
    x: ((ipc.at?.[0] ?? 0) - originX) * ratio + dx
    y: ((ipc.at?.[1] ?? 0) - originY) * ratio + dy
    width: (ipc.size?.[0] ?? 0) * ratio
    height: (ipc.size?.[1] ?? 0) * ratio
    z: moving ? 10 : ipc.floating ? 2 : 1
    opacity: moving ? 0.85 : 1
    radius: Theme.radius
    color: Theme.raised
    clip: true

    Label {
        anchors.centerIn: parent
        width: Math.min(implicitWidth, parent.width - 8)
        visible: !view.hasContent
        text: root.toplevel?.title ?? ""
        font.pixelSize: 11
        color: Theme.dim
    }
    ScreencopyView {
        id: view
        anchors.fill: parent
        captureSource: root.toplevel?.wayland ?? null
        live: true
    }
    Rectangle {
        anchors.fill: parent
        color: "transparent"
        radius: Theme.radius
        border.width: area.containsMouse || root.moving ? 2 : 1
        border.color: area.containsMouse || root.moving ? Theme.text : Theme.border
    }
    MouseArea {
        id: area
        property point start
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        cursorShape: root.moving ? Qt.ClosedHandCursor : Qt.PointingHandCursor
        onEntered: root.entered()
        onPressed: e => start = mapToItem(null, e.x, e.y)
        onPositionChanged: e => {
            if (!(pressedButtons & Qt.LeftButton)) return;
            const p = mapToItem(null, e.x, e.y);
            if (!root.moving && Math.hypot(p.x - start.x, p.y - start.y) < 8) return;
            if (!root.moving) { root.moving = true; root.dragStarted(); }
            root.dx = p.x - start.x;
            root.dy = p.y - start.y;
            root.dragged(p.x, p.y);
        }
        onReleased: e => {
            if (root.moving) {
                root.moving = false;
                root.dx = root.dy = 0;
                root.dropped();
            } else if (containsMouse) {
                if (e.button === Qt.MiddleButton) root.toplevel.wayland?.close();
                else root.chosen();
            }
        }
        onCanceled: if (root.moving) { root.moving = false; root.dx = root.dy = 0; root.dropped(); }
    }
}
