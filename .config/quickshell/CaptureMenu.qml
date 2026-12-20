import QtQuick

Picker {
    id: menu
    readonly property var modes: [
        ...(Capture.recording ? [{ id: "stop", icon: "\uf04d", title: "Arrêter l'enregistrement", accent: true }] : []),
        { id: "zone", icon: "\uf125", title: "Capturer une zone" },
        { id: "fenetre", icon: "\uf2d0", title: "Capturer une fenêtre" },
        { id: "ecran", icon: "\uf108", title: "Capturer l'écran" },
        ...(Capture.recording ? [] : [
            { id: "video-zone", icon: "\uf03d", title: "Filmer une zone" },
            { id: "video-ecran", icon: "\uf03d", title: "Filmer l'écran" },
            { id: "gif", icon: "\uf008", title: "GIF d'une zone" }
        ])
    ]
    placeholder: "Capture"
    results: modes.filter(m => Apps.plain(m.title).includes(Apps.plain(query).trim()))
    onAccepted: m => Capture.run(m.id)
    row: Item {
        property var entry
        implicitHeight: 42
        Label { x: 18; width: 22; height: parent.height; text: parent.entry?.icon ?? ""; color: parent.entry?.accent ? Theme.accent : Theme.dim }
        Label { x: 54; height: parent.height; text: parent.entry?.title ?? "" }
    }
}
