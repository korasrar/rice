import QtQuick

Column {
    id: root
    property date today
    property int offset: 0 // mois affiché, relatif au mois courant
    readonly property bool hovered: prev.hovered || next.hovered || days.hovered
    readonly property int cell: 30
    readonly property date month: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    // Semaine commençant le lundi
    readonly property int lead: (month.getDay() + 6) % 7

    function reset() { offset = 0; }
    function move(dir) {
        offset += dir;
        slide.from = dir * 24;
        change.restart();
    }

    width: cell * 7
    spacing: 4

    Item {
        width: parent.width
        height: 26
        IconButton { id: prev; anchors.left: parent.left; icon: "\uf053"; iconSize: 11; onClicked: root.move(-1) }
        Label {
            anchors.centerIn: parent
            font.bold: true
            text: {
                const s = root.month.toLocaleDateString(Qt.locale("fr_FR"), "MMMM yyyy");
                return s[0].toUpperCase() + s.slice(1);
            }
        }
        IconButton { id: next; anchors.right: parent.right; icon: "\uf054"; iconSize: 11; onClicked: root.move(1) }
    }

    Row {
        Repeater {
            model: ["L", "M", "M", "J", "V", "S", "D"]
            Label {
                required property string modelData
                width: root.cell
                height: 20
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                font.pixelSize: 11
                color: Theme.dim
            }
        }
    }

    MouseArea {
        id: days
        readonly property bool hovered: containsMouse
        property int acc: 0
        width: parent.width
        height: 6 * 26
        hoverEnabled: true
        onWheel: w => {
            acc += w.angleDelta.y;
            if (Math.abs(acc) >= 120) {
                root.move(acc > 0 ? -1 : 1);
                acc = 0;
            }
        }

        Grid {
            id: grid
            columns: 7
            transform: Translate { id: shift }
            Repeater {
                model: 42
                Rectangle {
                    id: day
                    required property int index
                    readonly property date date: new Date(root.month.getFullYear(), root.month.getMonth(), 1 - root.lead + index)
                    readonly property bool isToday: date.toDateString() === root.today.toDateString()
                    readonly property bool inMonth: date.getMonth() === root.month.getMonth()
                    readonly property bool hot: days.containsMouse
                        && Math.floor(days.mouseX / root.cell) === index % 7 && Math.floor(days.mouseY / 26) === Math.floor(index / 7)

                    width: root.cell
                    height: 26
                    radius: Theme.radius
                    color: isToday ? Theme.accent : hot ? Theme.raised : "transparent"
                    Behavior on color { ColorAnimation { duration: 120 } }
                    Label {
                        anchors.centerIn: parent
                        text: day.date.getDate()
                        font.bold: day.isToday
                        color: day.isToday ? Theme.bg : day.inMonth ? Theme.text : Theme.dim
                        opacity: day.inMonth || day.isToday ? 1 : 0.5
                    }
                }
            }
        }
        ParallelAnimation {
            id: change
            NumberAnimation { id: slide; target: shift; property: "x"; to: 0; duration: Theme.anim; easing.type: Easing.OutQuint }
            NumberAnimation { target: grid; property: "opacity"; from: 0; to: 1; duration: Theme.anim }
        }
    }
}
