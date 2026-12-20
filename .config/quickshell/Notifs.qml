pragma Singleton
import Quickshell
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root
    readonly property int timeoutUnit: 1
    readonly property int historyMax: 50
    property bool dnd: false
    property int unread: 0
    property var entries: [] // plus récente en premier
    property var popups: [] // à l'écran, y compris pendant l'animation de sortie
    readonly property var history: entries.filter(e => !e.ephemeral)

    NotificationServer {
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        actionsSupported: true
        imageSupported: true
        inlineReplySupported: true
        persistenceSupported: true
        onNotification: n => root.add(n)
    }
    Component { id: factory; NotifEntry {} }

    function add(n) {
        n.tracked = true;
        // Même étiquette : on remplace au lieu d'empiler (volume, changement de musique...)
        const tag = n.hints["x-dunst-stack-tag"] ?? n.hints["x-canonical-private-synchronous"] ?? "";
        let e = tag ? entries.find(x => x.tag === tag && x.appName === n.appName) : undefined;
        if (e) {
            const old = e.notif;
            e.notif = n;
            e.sync();
            old?.dismiss();
        } else {
            e = factory.createObject(root, { notif: n, tag: tag });
            e.sync();
            const entry = e;
            entry.closed.connect(() => root.forget(entry));
            entry.expired.connect(() => entry.ephemeral ? root.remove(entry) : entry.popup = false);
            entries = [entry, ...entries];
        }
        e.popup = !n.lastGeneration && (!dnd || e.critical);
        if (e.popup && !popups.includes(e)) popups = [e, ...popups];
        // 5 cartes au maximum à l'écran, les plus anciennes passent dans l'historique
        popups.filter(x => x.popup).slice(5).forEach(x => x.expired());
        if (e.ephemeral && !e.popup) return remove(e);
        if (!e.ephemeral && !n.lastGeneration && Panels.kind !== "controls") unread++;
        if (history.length > historyMax) remove(history[history.length - 1]);
    }
    function forget(e) {
        if (!entries.includes(e)) return;
        entries = entries.filter(x => x !== e);
        e.notif = null;
        e.popup = false;
        e.destroy(1000); // laisse finir l'animation de sortie
    }
    function remove(e) {
        const n = e.notif;
        forget(e);
        n?.dismiss();
    }
    function clear() { for (const e of [...history]) remove(e); unread = 0; }

    // Clic : action par défaut si l'application en propose une
    function activate(e) {
        const action = e.actions.find(a => a.identifier === "default");
        if (action) action.invoke();
        remove(e);
    }
}
