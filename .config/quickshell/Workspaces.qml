import Quickshell.Hyprland
import QtQuick

Row {
    id: root
    property HyprlandMonitor monitor
    readonly property int activeId: monitor?.activeWorkspace?.id ?? 1
    // 5 workspaces permanents, plus ceux ouverts au-delà
    readonly property var ids: [...new Set([1, 2, 3, 4, 5,
        ...Hyprland.workspaces.values.map(w => w.id).filter(i => i > 5)])].sort((a, b) => a - b)

    Repeater {
        model: root.ids
        Item {
            id: ws
            required property int modelData
            readonly property bool active: modelData === root.activeId
            readonly property var live: Hyprland.workspaces.values.find(w => w.id === modelData)
            readonly property bool occupied: (live?.toplevels.values.length ?? 0) > 0

            width: active ? 30 : 16
            height: Theme.barHeight
            Behavior on width { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutQuint } }

            Rectangle {
                anchors.centerIn: parent
                width: parent.width - 8
                height: 8
                radius: Theme.radius
                color: ws.active || ws.live?.urgent ? Theme.accent : ws.occupied ? Theme.text : "transparent"
                border.width: ws.active || ws.occupied || ws.live?.urgent ? 0 : 1
                border.color: Theme.dim
                Behavior on color { ColorAnimation { duration: Theme.anim } }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch(Hyprland.usingLua
                    ? `hl.dsp.focus({ workspace = ${ws.modelData} })` : `workspace ${ws.modelData}`)
            }
        }
    }
}
