import QtQuick

Rectangle {
    id: root
    property alias icon: glyph.text
    property alias iconSize: glyph.font.pixelSize
    property bool primary: false
    readonly property alias hovered: area.containsMouse
    signal clicked

    implicitWidth: 24
    implicitHeight: 24
    radius: Theme.radius
    opacity: enabled ? 1 : 0.3
    color: primary ? (area.containsMouse ? Qt.lighter(Theme.accent, 1.12) : Theme.accent)
                   : (area.containsMouse ? Theme.raised : "transparent")
    Behavior on color { ColorAnimation { duration: 120 } }

    Label {
        id: glyph
        anchors.centerIn: parent
        color: root.primary ? Theme.bg : Theme.text
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
