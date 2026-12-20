import QtQuick

Rectangle {
    id: root
    property alias text: label.text
    property bool primary: false
    property bool raised: false // posé sur un fond déjà clair
    signal clicked

    width: label.width + 20
    height: 24
    radius: Theme.radius
    color: primary ? Theme.accent : area.containsMouse !== raised ? Theme.border : Theme.raised
    Label {
        id: label
        anchors.centerIn: parent
        width: Math.min(implicitWidth, 200)
        font.pixelSize: 11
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
