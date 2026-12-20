import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: win
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    // Workspaces 1 à 5, plus les autres ouverts, sans les spéciaux (id négatif)
    readonly property var ids: [...new Set([1, 2, 3, 4, 5,
        ...Hyprland.workspaces.values.map(w => w.id).filter(i => i > 5)])].sort((a, b) => a - b)
    readonly property int columns: ids.length <= 6 ? 3 : ids.length <= 12 ? 4 : 5
    readonly property int rows: Math.ceil(ids.length / columns)
    readonly property real ratio: screen.height / screen.width
    readonly property real cellWidth: Math.min((width - 160 - (columns - 1) * 20) / columns,
        ((height - 160 - (rows - 1) * 20) / rows) / ratio)
    property int selected: monitor?.activeWorkspace?.id ?? 1

    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-overview"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    function dispatch(lua, classic) { Hyprland.dispatch(Hyprland.usingLua ? lua : classic); }
    function goTo(id) {
        Panels.close();
        dispatch(`hl.dsp.focus({ workspace = ${id} })`, `workspace ${id}`);
    }
    function focusWindow(t) {
        Panels.close();
        dispatch(`hl.dsp.focus({ window = "address:0x${t.address}" })`, `focuswindow address:0x${t.address}`);
    }
    function sendTo(t, id) {
        dispatch(`hl.dsp.window.move({ workspace = ${id}, window = "address:0x${t.address}", follow = false })`,
            `movetoworkspacesilent ${id},address:0x${t.address}`);
    }
    function step(delta) {
        const i = ids.indexOf(selected) + delta;
        if (i >= 0 && i < ids.length) selected = ids[i];
    }

    // Les positions ne sont pas poussées par Hyprland : on les relit après chaque changement
    Component.onCompleted: Hyprland.refreshToplevels()
    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (/^(openwindow|closewindow|movewindow|changefloatingmode|fullscreen)/.test(e.name)) refresh.restart();
        }
    }
    Timer { id: refresh; interval: 60; onTriggered: Hyprland.refreshToplevels() }

    Rectangle {
        id: backdrop
        anchors.fill: parent
        color: "#d90a0a0a"
        focus: true

        Keys.onPressed: e => {
            e.accepted = true;
            if (e.key === Qt.Key_Escape) Panels.close();
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.goTo(win.selected);
            else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) win.step(1);
            else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab) win.step(-1);
            else if (e.key === Qt.Key_Down) win.step(win.columns);
            else if (e.key === Qt.Key_Up) win.step(-win.columns);
            // Codes physiques, comme les raccourcis Hyprland : marche en AZERTY sans Maj
            else if (e.nativeScanCode >= 10 && e.nativeScanCode <= 19) win.goTo(e.nativeScanCode - 9);
            else e.accepted = false;
        }
        MouseArea { anchors.fill: parent; onClicked: Panels.close() }

        Grid {
            id: grid
            anchors.centerIn: parent
            columns: win.columns
            spacing: 20

            opacity: 0
            scale: 0.95
            Component.onCompleted: { opacity = 1; scale = 1; }
            Behavior on opacity { NumberAnimation { duration: 160 } }
            Behavior on scale { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutQuint } }

            Repeater {
                id: cells
                model: win.ids
                OverviewWorkspace {
                    required property int modelData
                    wsId: modelData
                    width: win.cellWidth
                    height: win.cellWidth * win.ratio
                    fallbackMonitor: win.monitor
                    selected: win.selected === modelData
                    dropTarget: grid.dropId === modelData
                    onHovered: win.selected = modelData
                    onChosen: win.goTo(modelData)
                    onWindowChosen: t => win.focusWindow(t)
                    onWindowDragged: (x, y) => grid.dropId = grid.idAt(x, y)
                    onWindowDropped: t => {
                        if (grid.dropId > 0 && grid.dropId !== modelData) win.sendTo(t, grid.dropId);
                        grid.dropId = 0;
                    }
                }
            }

            property int dropId: 0
            // x, y en coordonnées de la fenêtre
            function idAt(x, y) {
                for (let i = 0; i < cells.count; i++) {
                    const c = cells.itemAt(i), p = c.mapFromItem(null, x, y);
                    if (c.contains(p)) return c.wsId;
                }
                return 0;
            }
        }
    }
}
