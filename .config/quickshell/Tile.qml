import QtQuick

// Interrupteur : blanc = actif
Rectangle {
    id: root
    property string icon
    property string title
    property string subtitle
    property bool active: false
    property bool expandable: false
    signal clicked
    signal expandClicked

    height: 48
    radius: Theme.radius
    color: active ? Theme.text : area.containsMouse ? Theme.border : Theme.raised
    Behavior on color { ColorAnimation { duration: 120 } }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
    Label {
        id: glyph
        anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
        width: 20
        text: root.icon
        font.pixelSize: 16
        color: root.active ? Theme.bg : Theme.text
    }
    Column {
        anchors { left: glyph.right; leftMargin: 8; right: chevron.visible ? chevron.left : parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
        Label { width: parent.width; text: root.title; font.bold: true; font.pixelSize: 12; color: root.active ? Theme.bg : Theme.text }
        Label { width: parent.width; text: root.subtitle; font.pixelSize: 11; color: root.active ? "#4a4a4a" : Theme.dim }
    }
    Item {
        id: chevron
        visible: root.expandable
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
        width: 32
        Label { anchors.centerIn: parent; text: "\uf054"; font.pixelSize: 11; color: root.active ? Theme.bg : Theme.text }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expandClicked()
        }
    }
}
