pragma Singleton
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick

// Recherche et lancement pour le launcher
Singleton {
    id: root

    // Nombre de lancements par application, pour remonter les plus utilisées
    FileView {
        id: file
        path: Quickshell.statePath("launcher.json")
        blockLoading: true
        printErrors: false // absent au premier lancement
        JsonAdapter { id: store; property var counts: ({}) }
    }

    function plain(s) { return (s ?? "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase(); }

    function score(q, name, extra) {
        const n = plain(name);
        if (n.startsWith(q)) return 100;
        if (n.split(/[\s\-_.]+/).some(w => w.startsWith(q))) return 80;
        if (n.includes(q)) return 60;
        return plain(extra).includes(q) ? 30 : 0;
    }

    // Calcul : seuls des nombres et des opérateurs passent, donc rien d'exécutable
    function calculate(text) {
        if (!/^[\d\s+\-*\/().,%^]+$/.test(text) || !/\d.*[+\-*\/^%]/.test(text)) return null;
        const expr = text.replace(/,/g, ".").replace(/\d+\.?\d*|\.\d+/g, n => String(parseFloat(n)))
            .replace(/(\d+(?:\.\d+)?)\s*%/g, "($1/100)").replace(/\^/g, "**");
        try {
            const v = new Function("return (" + expr + ")")();
            return Number.isFinite(v) ? String(parseFloat(v.toPrecision(12))) : null;
        } catch (e) {
            return null; // expression incomplète pendant la frappe
        }
    }

    function search(text) {
        const q = plain(text).trim(), counts = store.counts;
        const uses = a => counts[a.id] ?? 0;
        const apps = [...DesktopEntries.applications.values]
            .map(a => ({ kind: "app", app: a, title: a.name, subtitle: a.genericName || a.comment, icon: a.icon,
                score: q ? score(q, a.name, [a.genericName, ...a.keywords, a.id].join(" ")) : 1 }))
            .filter(r => r.score > 0)
            .sort((a, b) => (b.score + Math.min(19, uses(b.app))) - (a.score + Math.min(19, uses(a.app)))
                || uses(b.app) - uses(a.app) || a.title.localeCompare(b.title));
        if (!q) return apps;

        const result = calculate(text);
        const calc = result === null ? [] : [{ kind: "calc", title: result, subtitle: "Entrée pour copier", icon: "" }];
        const windows = Hyprland.toplevels.values
            .filter(t => score(q, t.title, t.wayland?.appId) > 0)
            .map(t => ({ kind: "window", toplevel: t, title: t.title, subtitle: `fenêtre, workspace ${t.workspace?.name ?? "?"}`,
                icon: DesktopEntries.heuristicLookup(t.wayland?.appId ?? "")?.icon ?? "" }));
        return [...calc, ...apps, ...windows];
    }

    function run(r) {
        if (r.kind === "calc") return Quickshell.execDetached(["wl-copy", "--", r.title]);
        if (r.kind === "window") return Panels.focusWindow(r.toplevel);
        store.counts = Object.assign({}, store.counts, { [r.app.id]: (store.counts[r.app.id] ?? 0) + 1 });
        file.writeAdapter();
        Quickshell.execDetached({
            command: r.app.runInTerminal ? ["kitty", ...r.app.command] : r.app.command,
            workingDirectory: r.app.workingDirectory || Quickshell.env("HOME"),
            // Jeton du workspace où la barre a démarré : pas celui où on lance l'app
            environment: { HL_INITIAL_WORKSPACE_TOKEN: null }
        });
    }
}
