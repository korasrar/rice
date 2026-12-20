import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: win
    readonly property string home: Quickshell.env("HOME")
    readonly property string folder: home + "/Pictures/wallpaper"
    readonly property string current: {
        const p = state.text().trim();
        return p.startsWith("/") ? p : `${home}/${p}`;
    }

    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-wallpaper"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    // Le sélecteur reste ouvert pour comparer plusieurs fonds
    function apply(path) { Quickshell.execDetached([home + "/scripts/wallpaper.sh", path]); }

    FileView { id: state; path: win.home + "/.config/rice/wallpaper"; blockLoading: true; watchChanges: true; printErrors: false; onFileChanged: reload() }
    FolderListModel {
        id: files
        folder: "file://" + win.folder
        showDirs: false
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.gif"]
        caseSensitive: false
    }

    MouseArea { anchors.fill: parent; onClicked: Panels.close() }

    Island {
        id: card
        readonly property int columns: Math.max(1, Math.min(3, files.count))
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 40
        width: Math.max(420, columns * grid.cellWidth + 20)
        height: grid.height + 64

        opacity: 0
        transform: Translate { id: slide; y: 16 }
        Component.onCompleted: intro.start()
        ParallelAnimation {
            id: intro
            NumberAnimation { target: card; property: "opacity"; to: 1; duration: 140 }
            NumberAnimation { target: slide; property: "y"; to: 0; duration: Theme.anim; easing.type: Easing.OutQuint }
        }
        MouseArea { anchors.fill: parent } // un clic dans la carte ne ferme pas

        Label { x: 16; y: 14; text: "Fonds d'écran"; font.bold: true }
        NotifButton {
            anchors { right: parent.right; rightMargin: 14; top: parent.top; topMargin: 11 }
            text: "Ouvrir le dossier"
            onClicked: { Panels.close(); Quickshell.execDetached(["xdg-open", win.folder]); }
        }
        Label {
            anchors.centerIn: parent
            visible: files.status === FolderListModel.Ready && files.count === 0
            text: "Aucune image dans ~/Pictures/wallpaper"
            color: Theme.dim
        }

        GridView {
            id: grid
            x: (parent.width - width) / 2
            y: 48
            width: card.columns * cellWidth
            height: Math.max(1, Math.min(2, Math.ceil(files.count / card.columns))) * cellHeight
            cellWidth: 272
            cellHeight: 156
            clip: true
            focus: true
            model: files
            boundsBehavior: Flickable.StopAtBounds
            keyNavigationWraps: true
            Keys.onEscapePressed: Panels.close()
            Keys.onReturnPressed: if (currentItem) win.apply(currentItem.filePath)
            Keys.onEnterPressed: if (currentItem) win.apply(currentItem.filePath)

            delegate: Item {
                id: cell
                required property string filePath
                required property url fileUrl
                required property int index
                readonly property bool active: filePath === win.current
                width: grid.cellWidth
                height: grid.cellHeight
                Rectangle {
                    anchors { fill: parent; margins: 6 }
                    radius: Theme.radius
                    color: Theme.raised
                    Image {
                        anchors { fill: parent; margins: 2 }
                        source: cell.fileUrl
                        sourceSize.width: 520
                        fillMode: Image.PreserveAspectCrop
                        clip: true
                        asynchronous: true
                    }
                    Rectangle {
                        anchors.fill: parent
                        color: "transparent"
                        radius: Theme.radius
                        border.width: cell.active || cell.GridView.isCurrentItem ? 2 : 0
                        border.color: cell.active ? Theme.accent : Theme.text
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: grid.currentIndex = cell.index
                    onClicked: win.apply(cell.filePath)
                }
            }
        }
    }
}
