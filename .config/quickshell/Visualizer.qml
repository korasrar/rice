import QtQuick

// Barres en fond de l'îlot du lecteur
Row {
    id: root
    readonly property int bars: 40
    spacing: 3
    Repeater {
        model: root.bars
        Rectangle {
            required property int index
            anchors.bottom: parent.bottom
            width: (root.width - (root.bars - 1) * root.spacing) / root.bars
            height: root.height * Math.min(1, Cava.values[index] ?? 0)
            color: "#2a2a2a"
        }
    }
}
