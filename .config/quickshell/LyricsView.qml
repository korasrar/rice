import QtQuick

ListView {
    id: root
    readonly property int line: 24
    height: line * 5
    clip: true
    interactive: false
    model: Lyrics.lines
    currentIndex: Math.max(0, Lyrics.current)
    // La ligne chantée reste au milieu
    preferredHighlightBegin: line * 2
    preferredHighlightEnd: line * 3
    highlightRangeMode: ListView.StrictlyEnforceRange
    highlightMoveDuration: 350

    delegate: Label {
        required property var modelData
        required property int index
        readonly property bool active: index === Lyrics.current
        width: root.width
        height: root.line
        horizontalAlignment: Text.AlignHCenter
        text: modelData.text
        font.bold: active
        color: active ? Theme.text : Theme.dim
        opacity: active ? 1 : Math.abs(index - root.currentIndex) > 1 ? 0.45 : 0.8
        Behavior on opacity { NumberAnimation { duration: 250 } }
        Behavior on color { ColorAnimation { duration: 250 } }
    }
}
