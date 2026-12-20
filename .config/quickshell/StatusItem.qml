import QtQuick

// Icône + texte cliquable
Item {
    id: root
    property string icon
    property string text
    property bool alert: false
    property bool muted: false
    signal clicked
    signal rightClicked
    signal scrolled(int direction)

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.barHeight

    Row {
        id: row
        spacing: 6
        anchors.verticalCenter: parent.verticalCenter
        Label {
            text: root.icon
            visible: text !== ""
            color: root.alert ? Theme.accent : Theme.dim
        }
        Label {
            text: root.text
            visible: text !== ""
            color: root.alert ? Theme.accent : root.muted ? Theme.dim : Theme.text
        }
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => e.button === Qt.RightButton ? root.rightClicked() : root.clicked()
        property int acc: 0
        // Les touchpads envoient de petits deltas : on cumule jusqu'à un cran
        onWheel: w => {
            acc += w.angleDelta.y;
            if (Math.abs(acc) >= 120) {
                root.scrolled(acc > 0 ? 1 : -1);
                acc = 0;
            }
        }
    }
}
