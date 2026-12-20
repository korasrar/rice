import Quickshell
import Quickshell.Widgets
import QtQuick

Picker {
    placeholder: "Application, fenêtre ou calcul"
    results: Apps.search(query)
    onAccepted: r => Apps.run(r)
    row: Item {
        id: row
        property var entry
        readonly property string iconSource: entry?.icon ? Quickshell.iconPath(entry.icon, true) : ""
        implicitHeight: 46

        IconImage {
            id: icon
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            implicitSize: 26
            source: row.iconSource
            visible: row.iconSource !== ""
        }
        Label {
            visible: !icon.visible
            x: 14
            width: 26
            height: parent.height
            horizontalAlignment: Text.AlignHCenter
            text: row.entry?.kind === "calc" ? "=" : row.entry?.kind === "window" ? "\uf2d2" : "\uf013"
            font.pixelSize: 16
            color: row.entry?.kind === "calc" ? Theme.accent : Theme.dim
        }
        Column {
            anchors { left: parent.left; leftMargin: 54; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
            Label { width: parent.width; text: row.entry?.title ?? "" }
            Label { width: parent.width; visible: text !== ""; text: row.entry?.subtitle ?? ""; font.pixelSize: 11; color: Theme.dim }
        }
    }
}
