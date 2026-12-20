pragma Singleton
import Quickshell
import Quickshell.Hyprland
import QtQuick

// Un seul panneau ouvert à la fois : "media", "controls", "overview" ou "launcher"
Singleton {
    property string kind: ""
    property string screen: ""

    function isOpen(k, s) { return kind === k && screen === s; }
    function close() { kind = ""; }
    function toggle(k, s) {
        const target = s || Hyprland.focusedMonitor?.name || "";
        if (isOpen(k, target)) return close();
        screen = target;
        kind = k;
    }

    function focusWindow(t) {
        close();
        Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.focus({ window = "address:0x${t.address}" })` : `focuswindow address:0x${t.address}`);
    }
}
