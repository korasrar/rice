import QtQuick

// Une ligne d'état : icône puis contenu
Item {
    id: root
    property alias icon: glyph.text
    property bool alert: false
    default property alias content: row.data

    height: Math.max(18, row.height)
    Label { id: glyph; height: 18; color: root.alert ? Theme.accent : Theme.dim }
    Row {
        id: row
        anchors { left: parent.left; leftMargin: 26; right: parent.right }
        spacing: 16
    }
}
