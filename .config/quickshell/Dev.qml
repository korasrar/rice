pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// État des projets de développement ; le travail est fait par scripts/dev.sh
Singleton {
    id: root
    property var projects: []
    readonly property alias loading: status.running
    readonly property bool alert: projects.some(p => p.ci?.state === "failed" || p.docker?.bad.length > 0)
    readonly property string script: Quickshell.env("HOME") + "/scripts/dev.sh"

    property var errors: ({}) // projet -> dernière erreur de docker compose
    readonly property string busy: compose.running ? compose.name : ""
    property bool again: false

    // Une demande pendant une lecture en relance une : la première peut être déjà périmée
    function refresh() {
        if (status.running) again = true;
        else status.running = true;
    }
    function dockerToggle(name, up) {
        if (compose.running) return;
        compose.name = name;
        compose.command = [script, up ? "up" : "stop", name];
        compose.running = true;
    }
    function run(action, name) {
        Panels.close();
        Quickshell.execDetached([script, "open", action, name]);
    }
    // Prévient seulement d'un nouvel échec : ni au démarrage, ni après un changement de branche
    function notify(next) {
        for (const p of next) {
            const old = projects.find(o => o.name === p.name);
            if (p.ci?.state === "failed" && old?.ci && old.branch === p.branch && old.ci.id !== p.ci.id)
                Quickshell.execDetached([script, "notify", p.name, p.branch]);
        }
    }

    Process {
        id: status
        command: [root.script, "status"]
        onExited: if (root.again) {
            root.again = false;
            Qt.callLater(root.refresh);
        }
        stdout: StdioCollector {
            onStreamFinished: {
                let next;
                try { next = JSON.parse(text); } catch (e) { return; }
                root.notify(next);
                // Hors ligne : on garde le dernier état connu de la CI pour ne pas rater un échec
                root.projects = next.map(p => {
                    const old = root.projects.find(o => o.name === p.name);
                    return p.ci || old?.branch !== p.branch ? p : Object.assign(p, { ci: old.ci });
                });
            }
        }
    }
    Process {
        id: compose
        property string name
        stdout: StdioCollector {
            onStreamFinished: {
                root.errors = Object.assign({}, root.errors, { [compose.name]: text.trim() });
                root.refresh();
                settle.restart();
            }
        }
    }
    // Un conteneur peut planter juste après son démarrage
    Timer { id: settle; interval: 6000; onTriggered: root.refresh() }
    Timer { interval: 300000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.refresh() }
}
