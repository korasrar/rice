import Quickshell
import Quickshell.Wayland
import QtQuick

// Fenêtre de recherche commune : launcher, presse-papiers, captures
PanelWindow {
    id: win
    property var results: []
    property Component row // reçoit l'élément dans sa propriété "entry"
    property string placeholder
    property string emptyText: "Rien trouvé"
    property alias query: input.text
    property int rowHeight: 46
    signal accepted(var item)
    signal removed(var item)

    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-picker"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    function accept(i) {
        const r = results[i];
        if (!r) return;
        Panels.close();
        accepted(r);
    }

    MouseArea { anchors.fill: parent; onClicked: Panels.close() }

    Island {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.22
        width: 560
        height: 52 + (list.count > 0 ? list.height + 9 : empty.visible ? 44 : 0)
        clip: true

        opacity: 0
        transform: Translate { id: slide; y: -12 }
        Component.onCompleted: intro.start()
        ParallelAnimation {
            id: intro
            NumberAnimation { target: card; property: "opacity"; to: 1; duration: 140 }
            NumberAnimation { target: slide; property: "y"; to: 0; duration: Theme.anim; easing.type: Easing.OutQuint }
        }
        Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutQuint } }

        MouseArea { anchors.fill: parent } // un clic dans la carte ne ferme pas

        Label {
            id: glass
            x: 18
            height: 52
            text: "\uf002"
            color: Theme.accent
        }
        TextInput {
            id: input
            anchors { left: glass.right; leftMargin: 14; right: parent.right; rightMargin: 18 }
            height: 52
            verticalAlignment: TextInput.AlignVCenter
            color: Theme.text
            selectionColor: Theme.accent
            selectedTextColor: Theme.bg
            font.family: Theme.font
            font.pixelSize: 16
            clip: true
            focus: true
            onTextChanged: list.currentIndex = 0

            Keys.onPressed: e => {
                e.accepted = true;
                if (e.key === Qt.Key_Escape) Panels.close();
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.accept(list.currentIndex);
                else if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) list.incrementCurrentIndex();
                else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) list.decrementCurrentIndex();
                else if (e.key === Qt.Key_Delete && input.cursorPosition === input.length && win.results[list.currentIndex]) win.removed(win.results[list.currentIndex]);
                else e.accepted = false;
            }
            Label {
                anchors.fill: parent
                visible: input.text === ""
                text: win.placeholder
                font.pixelSize: 16
                color: Theme.dim
            }
        }
        Rectangle { y: 52; width: parent.width; height: 1; color: Theme.border; visible: list.count > 0 || empty.visible }

        Label {
            id: empty
            visible: list.count === 0
            y: 53
            width: parent.width
            height: 43
            horizontalAlignment: Text.AlignHCenter
            text: win.emptyText
            color: Theme.dim
        }

        ListView {
            id: list
            y: 57
            x: 4
            width: parent.width - 8
            height: Math.min(contentHeight, 8 * 46)
            model: win.results
            clip: true
            keyNavigationWraps: true
            highlightMoveDuration: 120
            boundsBehavior: Flickable.StopAtBounds
            highlight: Rectangle {
                color: Theme.raised
                radius: Theme.radius
                Rectangle { width: 2; height: parent.height; color: Theme.accent }
            }
            delegate: Item {
                id: row
                required property var modelData
                required property int index
                width: list.width
                height: content.item?.implicitHeight || win.rowHeight
                Loader {
                    id: content
                    anchors.fill: parent
                    sourceComponent: win.row
                    onLoaded: item.entry = row.modelData
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: list.currentIndex = row.index
                    onClicked: win.accept(row.index)
                }
            }
        }
    }
}
