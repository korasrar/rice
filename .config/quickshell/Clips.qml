pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Historique du presse-papiers, stocké par cliphist
Singleton {
    id: root
    property var entries: []
    readonly property string thumbs: Quickshell.env("XDG_RUNTIME_DIR") + "/rice-clips"

    function refresh() { list.running = true; }
    function search(text) {
        const q = Apps.plain(text).trim();
        return q ? entries.filter(e => Apps.plain(e.text).includes(q)) : entries;
    }
    function copy(e) { Quickshell.execDetached(["sh", "-c", 'printf "%s\\t" "$1" | cliphist decode | wl-copy', "_", e.id]); }
    function remove(e) {
        entries = entries.filter(x => x !== e);
        Quickshell.execDetached(["sh", "-c", 'printf "%s\\t" "$1" | cliphist delete', "_", e.id]);
    }

    Process {
        id: list
        command: ["sh", "-c", "command -v cliphist >/dev/null && cliphist list"]
        stdout: StdioCollector {
            onStreamFinished: root.entries = text.split("\n").filter(l => l.includes("\t")).map(l => {
                const tab = l.indexOf("\t"), preview = l.slice(tab + 1);
                const image = preview.match(/^\[\[ binary data (.+?) (\w+) (\d+x\d+) \]\]$/);
                return { id: l.slice(0, tab), image: image !== null,
                    text: image ? `Image ${image[2]}  ${image[3]}  ${image[1]}` : preview };
            })
        }
    }
}
