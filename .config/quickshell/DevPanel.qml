import QtQuick
import QtQuick.Window

Column {
    id: root
    width: 360
    spacing: 12
    focus: true
    Keys.onPressed: e => {
        e.accepted = true;
        if (e.key === Qt.Key_Escape) Panels.close();
        else if (e.key === Qt.Key_Tab || e.key === Qt.Key_Down || e.key === Qt.Key_Right) step(true);
        else if (e.key === Qt.Key_Backtab || e.key === Qt.Key_Up || e.key === Qt.Key_Left) step(false);
        else e.accepted = false;
    }
    function step(forward) { (Window.activeFocusItem ?? root).nextItemInFocusChain(forward)?.forceActiveFocus(Qt.TabFocusReason); }
    // Un bouton choisi qui disparaît laisserait le panneau sourd au clavier, Échap compris
    readonly property Item focused: Window.activeFocusItem
    onFocusedChanged: Qt.callLater(root.recover) // après coup : changer le focus ici relancerait la liaison
    function recover() { if (Panels.kind === "dev" && (!focused || focused === parent)) root.forceActiveFocus(); }

    Component.onCompleted: Dev.refresh()

    Item {
        width: parent.width
        height: 24
        Label { anchors.verticalCenter: parent.verticalCenter; text: "Projets"; font.bold: true }
        Label {
            anchors { right: reload.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
            visible: Dev.loading
            text: "actualisation..."
            font.pixelSize: 11
            color: Theme.dim
        }
        IconButton {
            id: reload
            anchors.right: parent.right
            icon: "\uf021"
            opacity: Dev.loading ? 0.3 : 1 // pas désactivé : il perdrait le focus
            onClicked: Dev.refresh()
            activeFocusOnTab: true
            border.width: activeFocus ? 2 : 0
            border.color: Theme.text
            Keys.onReturnPressed: clicked()
            Keys.onEnterPressed: clicked()
            Keys.onSpacePressed: clicked()
        }
    }
    Repeater {
        model: Dev.projects.length // un nombre : les cartes, et donc le focus, survivent aux actualisations
        DevCard {
            required property int index
            width: root.width
            project: Dev.projects[index] ?? {}
        }
    }
}
