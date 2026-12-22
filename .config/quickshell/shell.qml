//@ pragma UseQApplication
import Quickshell
import Quickshell.Io
import QtQuick

ShellRoot {
    Variants {
        model: Quickshell.screens
        Scope {
            id: scope
            required property ShellScreen modelData
            Bar { screen: scope.modelData }
            // Chargé seulement à l'ouverture : aucune capture de fenêtre en arrière-plan
            LazyLoader {
                active: Panels.isOpen("overview", scope.modelData.name)
                Overview { screen: scope.modelData }
            }
            LazyLoader {
                active: Panels.isOpen("launcher", scope.modelData.name)
                Launcher { screen: scope.modelData }
            }
            LazyLoader {
                active: Panels.isOpen("clipboard", scope.modelData.name)
                Clipboard { screen: scope.modelData }
            }
            LazyLoader {
                active: Panels.isOpen("capture", scope.modelData.name)
                CaptureMenu { screen: scope.modelData }
            }
            LazyLoader {
                active: Panels.isOpen("wallpaper", scope.modelData.name)
                WallpaperPicker { screen: scope.modelData }
            }
        }
    }

    NotifPopups {}

    // qs ipc call <media|controls|dev|overview|launcher|clipboard|capture|wallpaper> toggle
    IpcHandler { target: "media"; function toggle(): void { Panels.toggle("media", ""); } }
    IpcHandler { target: "controls"; function toggle(): void { Panels.toggle("controls", ""); } }
    IpcHandler { target: "dev"; function toggle(): void { Panels.toggle("dev", ""); } }
    IpcHandler { target: "overview"; function toggle(): void { Panels.toggle("overview", ""); } }
    IpcHandler { target: "launcher"; function toggle(): void { Panels.toggle("launcher", ""); } }
    IpcHandler { target: "clipboard"; function toggle(): void { Panels.toggle("clipboard", ""); } }
    IpcHandler { target: "wallpaper"; function toggle(): void { Panels.toggle("wallpaper", ""); } }
    IpcHandler {
        target: "capture"
        function toggle(): void { Panels.toggle("capture", ""); }
        function started(): void { Capture.started(); } // appelé par scripts/capture.sh
    }
}
