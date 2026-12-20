import Quickshell.Hyprland
import QtQuick

Rectangle {
    id: root
    property int wsId
    property HyprlandMonitor fallbackMonitor
    property bool selected: false
    property bool dropTarget: false
    signal hovered
    signal chosen
    signal windowChosen(HyprlandToplevel toplevel)
    signal windowDragged(real x, real y)
    signal windowDropped(HyprlandToplevel toplevel)

    property int dragging: 0
    readonly property HyprlandWorkspace workspace: Hyprland.workspaces.values.find(w => w.id === wsId) ?? null
    readonly property HyprlandMonitor monitor: workspace?.monitor ?? fallbackMonitor
    // Les positions Hyprland sont logiques : taille physique / échelle
    readonly property real ratio: monitor ? width / (monitor.width / monitor.scale) : 0.2

    // Au-dessus des autres cases pendant un glisser
    z: dragging > 0 ? 10 : 0
    radius: Theme.radius
    color: Theme.bg
    border.width: selected || dropTarget ? 2 : 1
    border.color: selected || dropTarget ? Theme.accent : Theme.border

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: root.hovered()
        onClicked: root.chosen()
    }
    Label {
        anchors.centerIn: parent
        text: root.wsId
        font.pixelSize: 48
        font.bold: true
        color: Theme.raised
    }

    Repeater {
        model: Hyprland.toplevels.values.filter(t => t.workspace?.id === root.wsId)
        OverviewWindow {
            required property HyprlandToplevel modelData
            toplevel: modelData
            ratio: root.ratio
            originX: root.monitor?.x ?? 0
            originY: root.monitor?.y ?? 0
            onEntered: root.hovered()
            onChosen: root.windowChosen(modelData)
            onDragStarted: root.dragging++
            onDragged: (x, y) => root.windowDragged(x, y)
            onDropped: { root.dragging--; root.windowDropped(modelData); }
        }
    }

    Rectangle {
        anchors { left: parent.left; top: parent.top; margins: 8 }
        z: 5
        width: 22
        height: 22
        radius: Theme.radius
        color: root.selected ? Theme.accent : Theme.raised
        Label { anchors.centerIn: parent; text: root.wsId; font.pixelSize: 11; font.bold: true; color: root.selected ? Theme.bg : Theme.text }
    }
}
