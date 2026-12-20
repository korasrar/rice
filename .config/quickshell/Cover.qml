import QtQuick

Rectangle {
    property int size
    width: size
    height: size
    radius: Theme.radius
    color: Theme.raised
    Label {
        anchors.centerIn: parent
        visible: art.status !== Image.Ready
        text: "\uf001"
        font.pixelSize: parent.size * 0.45
        color: Theme.dim
    }
    Image {
        id: art
        anchors.fill: parent
        source: Media.player?.trackArtUrl ?? ""
        sourceSize: Qt.size(208, 208)
        fillMode: Image.PreserveAspectCrop
        clip: true
        asynchronous: true
    }
}
