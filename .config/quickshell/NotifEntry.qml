import Quickshell
import Quickshell.Services.Notifications
import QtQuick

// Copie d'une notification : reste affichable pendant l'animation de sortie
QtObject {
    id: root
    property Notification notif
    property string tag
    property string appName
    property string summary
    property string body
    property string icon
    property int urgency: NotificationUrgency.Normal
    property int value: -1 // barre de progression, -1 : aucune
    property bool ephemeral: false
    property bool popup: false
    property bool held: false // souris dessus ou réponse en cours
    property var actions: []
    property bool canReply: false
    property date time: new Date()
    property real cardHeight: 0 // renseignée par la carte à l'écran
    signal closed
    signal expired

    readonly property bool critical: urgency === NotificationUrgency.Critical

    function iconSource(n) {
        for (const s of [n.image, n.appIcon, DesktopEntries.heuristicLookup(n.desktopEntry || n.appName)?.icon]) {
            if (!s) continue;
            if (s.startsWith("/")) return "file://" + s;
            if (s.includes("://")) return s;
            const p = Quickshell.iconPath(s, true);
            if (p) return p;
        }
        return "";
    }
    function sync() {
        if (!notif) return;
        appName = notif.appName;
        summary = notif.summary;
        // Pas d'images distantes dans le texte
        body = notif.body.replace(/<img[^>]*>/gi, "").trim().replace(/\n/g, "<br>");
        icon = iconSource(notif);
        urgency = notif.urgency;
        value = notif.hints["value"] ?? -1;
        ephemeral = notif.transient;
        actions = [...notif.actions];
        canReply = notif.hasInlineReply;
        time = new Date();
        restart();
    }
    function restart() {
        // expireTimeout : -1 = au choix du serveur, 0 = jamais
        const asked = notif?.expireTimeout ?? -1;
        timer.interval = asked > 0 ? asked * Notifs.timeoutUnit : urgency === NotificationUrgency.Low ? 4000 : 6000;
        timer.sticky = asked === 0 || (asked < 0 && critical);
        timer.restart();
    }
    onPopupChanged: if (!popup) leave.start(); else leave.stop()
    property Timer leave: Timer { interval: 220; onTriggered: Notifs.popups = Notifs.popups.filter(x => x !== root) }
    onHeldChanged: if (!held) timer.restart()

    property Timer timer: Timer {
        property bool sticky: false
        running: root.popup && !root.held && !sticky
        onTriggered: root.expired()
    }
    property Connections links: Connections {
        target: root.notif
        function onClosed() { root.closed(); }
        // Mise à jour sur place par l'application
        function onSummaryChanged() { root.sync(); }
        function onBodyChanged() { root.sync(); }
        function onHintsChanged() { root.sync(); }
    }
}
