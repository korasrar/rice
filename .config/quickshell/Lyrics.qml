pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Paroles synchronisées depuis lrclib.net. Rien n'est envoyé tant que le lecteur n'est pas déplié.
Singleton {
    id: root
    property var lines: [] // { time, text }
    property int current: -1
    property var cache: ({})

    readonly property var player: Media.player
    // Un album renseigné distingue la musique des vidéos du navigateur
    readonly property bool song: player !== null && player.trackTitle !== "" && player.trackArtist !== "" && player.trackAlbum !== ""
    readonly property string key: song ? [player.trackArtist, player.trackTitle, player.trackAlbum].join("\n") : ""
    readonly property bool active: Panels.kind === "media" && key !== ""
    onActiveChanged: if (active) settle.restart()
    onKeyChanged: {
        lines = [];
        current = -1;
        if (active) settle.restart();
    }
    // Les métadonnées d'un morceau arrivent en plusieurs fois
    Timer { id: settle; interval: 300; onTriggered: root.load() }

    function load() {
        if (!active) return;
        if (cache[key]) { lines = cache[key]; return; }
        request.running = false;
        request.key = key;
        request.length = player.length;
        request.command = ["curl", "-sf", "--max-time", "10", "-A", "quickshell-lyrics", "-G", "https://lrclib.net/api/search",
            "--data-urlencode", "track_name=" + player.trackTitle.replace(/ - [^-]*remaster[^-]*$/i, ""),
            "--data-urlencode", "artist_name=" + (player.trackArtists[0] ?? player.trackArtist)];
        request.running = true;
    }
    function parse(text) {
        const out = [];
        for (const l of text.split("\n")) {
            const m = l.match(/^((?:\[\d+:\d+(?:[.:]\d+)?\])+)(.*)$/);
            if (!m) continue;
            for (const stamp of m[1].slice(1, -1).split("][")) {
                const t = stamp.match(/^(\d+):(.+)$/);
                out.push({ time: Number(t[1]) * 60 + parseFloat(t[2].replace(":", ".")), text: m[2].trim() || "♪" });
            }
        }
        return out.sort((a, b) => a.time - b.time);
    }
    // Version la plus proche en durée : une autre version serait décalée
    function pick(results, length) {
        const ok = results.filter(r => r.syncedLyrics && (length <= 0 || Math.abs(r.duration - length) <= 4));
        ok.sort((a, b) => Math.abs(a.duration - length) - Math.abs(b.duration - length));
        return ok.length > 0 ? parse(ok[0].syncedLyrics) : [];
    }

    Process {
        id: request
        property string key
        property real length
        stdout: StdioCollector {
            onStreamFinished: {
                if (text === "") return; // hors ligne : on réessaiera à la prochaine ouverture
                let found = [];
                try { found = root.pick(JSON.parse(text), request.length); } catch (e) { return; }
                root.cache[request.key] = found;
                if (request.key === root.key) root.lines = found;
            }
        }
    }
    Timer {
        interval: 150
        repeat: true
        triggeredOnStart: true
        running: root.active && root.lines.length > 0
        onTriggered: {
            const now = root.player.position + 0.15;
            let i = -1;
            while (i + 1 < root.lines.length && root.lines[i + 1].time <= now) i++;
            root.current = i;
        }
    }
}
