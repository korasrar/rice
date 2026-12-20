import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick

PanelWindow {
    id: win
    readonly property int rowHeight: 46
    readonly property var results: Apps.search(input.text)

    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-launcher"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    function accept(i) {
        const r = results[i];
        if (!r) return;
        Panels.close();
        Apps.run(r);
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
                else e.accepted = false;
            }
            Label {
                anchors.fill: parent
                visible: input.text === ""
                text: "Application, fenêtre ou calcul"
                font.pixelSize: 16
                color: Theme.dim
            }
        }
        Rectangle { y: 52; width: parent.width; height: 1; color: Theme.border; visible: list.count > 0 || empty.visible }

        Label {
            id: empty
            visible: list.count === 0 && input.text !== ""
            y: 53
            width: parent.width
            height: 43
            horizontalAlignment: Text.AlignHCenter
            text: "Rien trouvé"
            color: Theme.dim
        }

        ListView {
            id: list
            y: 57
            x: 4
            width: parent.width - 8
            height: Math.min(8, count) * win.rowHeight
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
                readonly property string iconSource: modelData.icon ? Quickshell.iconPath(modelData.icon, true) : ""
                width: list.width
                height: win.rowHeight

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
                    text: row.modelData.kind === "calc" ? "=" : row.modelData.kind === "window" ? "\uf2d2" : "\uf013"
                    font.pixelSize: 16
                    color: row.modelData.kind === "calc" ? Theme.accent : Theme.dim
                }
                Column {
                    anchors { left: parent.left; leftMargin: 54; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    Label { width: parent.width; text: row.modelData.title }
                    Label { width: parent.width; visible: text !== ""; text: row.modelData.subtitle ?? ""; font.pixelSize: 11; color: Theme.dim }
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
