//@ pragma UseQApplication
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick

ShellRoot {
    id: root
    // Écran dont le lecteur est déplié
    property string openOn: ""
    function toggle(name) { openOn = openOn === name ? "" : name; }

    Variants {
        model: Quickshell.screens
        Bar {
            required property ShellScreen modelData
            screen: modelData
            mediaOpen: root.openOn === modelData.name
            onMediaToggled: root.toggle(modelData.name)
            onMediaClosed: root.openOn = ""
        }
    }

    // qs ipc call media toggle
    IpcHandler {
        target: "media"
        function toggle(): void { root.toggle(Hyprland.focusedMonitor?.name ?? ""); }
    }
}
