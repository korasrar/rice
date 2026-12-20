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
        }
    }

    // qs ipc call <media|controls|overview> toggle
    IpcHandler { target: "media"; function toggle(): void { Panels.toggle("media", ""); } }
    IpcHandler { target: "controls"; function toggle(): void { Panels.toggle("controls", ""); } }
    IpcHandler { target: "overview"; function toggle(): void { Panels.toggle("overview", ""); } }
}
