import QtQuick

Island {
    id: root
    property bool controls: false
    signal toggled

    property bool hoverOpen: false
    readonly property bool calendarOpen: hoverOpen && !controls
    readonly property bool hot: status.clockHovered || (hoverOpen && (hover.hovered || calendar.hovered))

    width: Math.max(status.implicitWidth + 24, controls ? 388 : calendarOpen ? calendar.width + 28 : 0)
    height: Theme.barHeight + (controls && panel.item ? panel.item.implicitHeight + 24 : calendarOpen ? calendar.height + 18 : 0)
    clip: true

    Behavior on width { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutQuint } }
    Behavior on height { NumberAnimation { duration: 340; easing.type: Easing.OutQuint } }

    // Délais : évite l'ouverture au simple passage et la fermeture au moindre écart
    onHotChanged: delay.restart()
    Timer {
        id: delay
        interval: root.hot ? 120 : 250
        onTriggered: {
            if (root.hot && !root.hoverOpen) calendar.reset();
            root.hoverOpen = root.hot;
        }
    }
    HoverHandler { id: hover }

    Status {
        id: status
        anchors { right: parent.right; rightMargin: 12; top: parent.top }
        onControlsClicked: root.toggled()
    }

    Calendar {
        id: calendar
        today: status.date
        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.barHeight + (root.calendarOpen ? 6 : -8)
        opacity: root.calendarOpen ? 1 : 0
        visible: opacity > 0
        Behavior on y { NumberAnimation { duration: 340; easing.type: Easing.OutQuint } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
    }

    Loader {
        id: panel
        active: root.controls || opacity > 0
        focus: root.controls
        width: 360
        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.barHeight + (root.controls ? 10 : -6)
        opacity: root.controls ? 1 : 0
        sourceComponent: ControlPanel {}
        Behavior on y { NumberAnimation { duration: 340; easing.type: Easing.OutQuint } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
    }
}
