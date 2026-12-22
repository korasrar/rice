import Quickshell
import QtQuick

// Texte qui ouvre une page dans le navigateur ; simple texte sans url
Label {
    id: root
    property string url
    property bool alert: false

    height: 18
    font.pixelSize: 12
    font.underline: url !== "" && (area.containsMouse || activeFocus)
    color: alert ? Theme.accent : Theme.text

    activeFocusOnTab: url !== ""
    Keys.onReturnPressed: open()
    Keys.onEnterPressed: open()
    Keys.onSpacePressed: open()
    Rectangle {
        anchors { fill: parent; margins: -3 }
        visible: root.activeFocus
        color: "transparent"
        radius: Theme.radius
        border.width: 1
        border.color: Theme.text
    }

    function open() {
        if (url === "") return;
        Panels.close();
        Quickshell.execDetached(["xdg-open", url]);
    }
    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.url !== ""
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.open()
    }
}
