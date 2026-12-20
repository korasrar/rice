import QtQuick

Island {
    id: root
    property bool open: false
    readonly property bool hot: status.clockHovered || (open && (hover.hovered || calendar.hovered))

    width: Math.max(status.implicitWidth + 24, open ? calendar.width + 28 : 0)
    height: open ? Theme.barHeight + calendar.height + 18 : Theme.barHeight
    clip: true

    Behavior on width { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutQuint } }
    Behavior on height { NumberAnimation { duration: 340; easing.type: Easing.OutQuint } }

    // Délais : évite l'ouverture au simple passage et la fermeture au moindre écart
    onHotChanged: delay.restart()
    Timer {
        id: delay
        interval: root.hot ? 120 : 250
        onTriggered: {
            if (root.hot && !root.open) calendar.reset();
            root.open = root.hot;
        }
    }
    HoverHandler { id: hover }

    Status {
        id: status
        anchors { right: parent.right; rightMargin: 12; top: parent.top }
    }

    Calendar {
        id: calendar
        today: status.date
        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.barHeight + (root.open ? 6 : -8)
        opacity: root.open ? 1 : 0
        visible: opacity > 0
        Behavior on y { NumberAnimation { duration: 340; easing.type: Easing.OutQuint } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
    }
}
