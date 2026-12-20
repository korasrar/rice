pragma Singleton
import Quickshell
import Quickshell.Hyprland
import QtQuick

// Un seul panneau ouvert à la fois : "media", "controls" ou "overview"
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
}
