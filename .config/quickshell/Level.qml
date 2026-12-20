import QtQuick

// Curseur horizontal : glisser, cliquer ou molette
Row {
    id: root
    property string icon
    property string label
    property real value: 0
    property bool muted: false
    signal moved(real value)
    signal iconClicked

    height: 24
    spacing: 10

    IconButton { id: button; icon: root.icon; opacity: root.muted ? 0.4 : 1; onClicked: root.iconClicked() }
    Label {
        id: name
        visible: text !== ""
        width: visible ? 84 : 0
        height: parent.height
        text: root.label
        font.pixelSize: 11
    }
    Item {
        width: root.width - button.width - percent.width - (name.visible ? name.width + 30 : 20)
        height: parent.height
        Rectangle {
            width: parent.width
            height: 6
            anchors.verticalCenter: parent.verticalCenter
            radius: Theme.radius
            color: Theme.border
            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, root.value))
                height: parent.height
                radius: parent.radius
                color: root.muted ? Theme.dim : Theme.text
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function set(x) { root.moved(Math.max(0, Math.min(1, x / width))); }
            onPressed: e => set(e.x)
            onPositionChanged: e => set(e.x)
            onWheel: w => root.moved(Math.max(0, Math.min(1, root.value + w.angleDelta.y / 120 * 0.05)))
        }
    }
    Label {
        id: percent
        width: 36
        height: parent.height
        horizontalAlignment: Text.AlignRight
        font.pixelSize: 11
        color: Theme.dim
        text: Math.round(root.value * 100) + "%"
    }
}
