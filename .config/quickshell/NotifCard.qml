import Quickshell
import Quickshell.Widgets
import QtQuick

Rectangle {
    id: root
    property NotifEntry entry
    property bool inHistory: false
    property bool replying: false
    readonly property var buttons: (entry?.actions ?? []).filter(a => a.identifier !== "default" && a.text !== "")

    implicitHeight: content.implicitHeight + 24
    radius: Theme.radius
    color: inHistory ? Theme.raised : Theme.bg
    border.width: inHistory ? 0 : 1
    border.color: entry?.critical ? Theme.accent : Theme.border

    HoverHandler { id: hover }
    // "held" suspend la disparition ; l'historique n'a pas de minuterie
    Binding { target: root.entry; property: "held"; value: hover.hovered || root.replying; when: root.entry !== null && !root.inHistory }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: e => {
            if (!root.entry) return;
            if (e.button === Qt.RightButton) Notifs.remove(root.entry);
            else Notifs.activate(root.entry);
        }
    }

    Column {
        id: content
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
        spacing: 10

        Row {
            width: parent.width
            spacing: 12
            Image {
                id: icon
                width: 44
                height: 44
                visible: status === Image.Ready
                source: root.entry?.icon ?? ""
                sourceSize: Qt.size(88, 88)
                fillMode: Image.PreserveAspectCrop
                clip: true
                asynchronous: true
            }
            Column {
                width: parent.width - (icon.visible ? icon.width + 12 : 0)
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Item {
                    width: parent.width
                    height: title.implicitHeight
                    Label {
                        id: title
                        anchors { left: parent.left; right: when.left; rightMargin: 8 }
                        text: root.entry?.summary ?? ""
                        font.bold: true
                    }
                    Label {
                        id: when
                        anchors { right: parent.right; baseline: title.baseline }
                        text: root.inHistory ? Qt.formatTime(root.entry?.time, "HH:mm") : root.entry?.critical ? "\uf06a" : ""
                        font.pixelSize: 11
                        color: root.inHistory ? Theme.dim : Theme.accent
                    }
                }
                Label {
                    width: parent.width
                    visible: text !== ""
                    text: root.entry?.body ?? ""
                    textFormat: Text.StyledText
                    wrapMode: Text.Wrap
                    maximumLineCount: root.inHistory ? 2 : 5
                    font.pixelSize: 12
                    color: "#b4b4b4"
                    linkColor: Theme.accent
                    onLinkActivated: url => { if (/^https?:/.test(url)) Qt.openUrlExternally(url); }
                }
            }
        }

        Rectangle {
            visible: (root.entry?.value ?? -1) >= 0
            width: parent.width
            height: 4
            radius: Theme.radius
            color: Theme.border
            Rectangle {
                width: parent.width * Math.max(0, Math.min(100, root.entry?.value ?? 0)) / 100
                height: parent.height
                radius: parent.radius
                color: Theme.accent
                Behavior on width { NumberAnimation { duration: 120 } }
            }
        }

        Flow {
            width: parent.width
            spacing: 6
            visible: !root.replying && (root.buttons.length > 0 || (root.entry?.canReply ?? false))
            NotifButton {
                visible: !root.inHistory && (root.entry?.canReply ?? false)
                text: "Répondre"
                primary: true
                onClicked: root.replying = true
            }
            Repeater {
                model: root.buttons
                NotifButton {
                    required property var modelData
                    text: modelData.text
                    raised: root.inHistory
                    onClicked: {
                        const e = root.entry;
                        modelData.invoke();
                        if (e) Notifs.remove(e);
                    }
                }
            }
        }

        Loader {
            width: parent.width
            active: root.replying
            visible: active
            sourceComponent: Rectangle {
                height: 28
                radius: Theme.radius
                color: Theme.raised
                border.width: 1
                border.color: Theme.accent
                TextInput {
                    anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 12
                    clip: true
                    Component.onCompleted: forceActiveFocus()
                    Keys.onEscapePressed: root.replying = false
                    onAccepted: {
                        const e = root.entry;
                        if (text.trim() === "" || !e?.notif) return;
                        e.notif.sendInlineReply(text);
                        root.replying = false;
                        Notifs.remove(e);
                    }
                }
            }
        }
    }
}
