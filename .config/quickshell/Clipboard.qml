import Quickshell
import Quickshell.Io
import QtQuick

Picker {
    placeholder: "Presse-papiers (Suppr pour effacer)"
    emptyText: query ? "Rien trouvé" : "Historique vide"
    results: Clips.search(query)
    onAccepted: e => Clips.copy(e)
    onRemoved: e => Clips.remove(e)
    Component.onCompleted: Clips.refresh()
    row: Item {
        id: row
        property var entry
        readonly property bool image: entry?.image ?? false
        readonly property string thumb: `${Clips.thumbs}/${entry?.id}`
        implicitHeight: image ? 84 : 38

        onEntryChanged: if (entry.image) {
            decoder.command = ["sh", "-c", 'umask 077; mkdir -p "$1" && printf "%s\\t" "$2" | cliphist decode > "$1/$2"', "_", Clips.thumbs, entry.id];
            decoder.running = true;
        }
        // Miniature décodée seulement quand la ligne est affichée
        Process {
            id: decoder
            onExited: code => { if (code === 0) picture.source = "file://" + row.thumb; }
        }
        Image {
            id: picture
            x: 14
            width: 124
            height: 70
            anchors.verticalCenter: parent.verticalCenter
            visible: row.image
            sourceSize: Qt.size(248, 140)
            fillMode: Image.PreserveAspectFit
            horizontalAlignment: Image.AlignLeft
            asynchronous: true
            cache: false
        }
        Label {
            anchors { left: parent.left; leftMargin: row.image ? 152 : 14; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
            text: row.entry?.text ?? ""
            color: row.image ? Theme.dim : Theme.text
        }
    }
}
