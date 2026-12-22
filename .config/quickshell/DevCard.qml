import QtQuick

// Un projet : git, GitHub, Docker et les actions utiles
Rectangle {
    id: root
    property var project
    readonly property var ci: project.ci
    readonly property var docker: project.docker
    readonly property bool ciFailed: ci?.state === "failed"
    readonly property bool dockerFailed: docker?.bad.length > 0

    function gitText() {
        const parts = [project.dirty > 0 ? `${project.dirty} non commité${project.dirty > 1 ? "s" : ""}` : "propre"];
        if (project.branch && project.unpushed === null) parts.push("jamais poussée");
        else if (project.unpushed > 0) parts.push(`${project.unpushed} à pousser`);
        // Sur la branche de base, l'avance et les commits à pousser sont la même chose
        if (project.ahead > 0 && project.branch !== project.base) parts.push(`+${project.ahead} sur ${project.base}`);
        if (project.behind > 0) parts.push(`-${project.behind} sur ${project.base}`);
        if (!project.fetched) parts.push("hors ligne");
        return parts.join("  ·  ");
    }
    readonly property var ciStates: ({ failed: "CI en échec", running: "CI en cours", ok: "CI ok", cancelled: "CI annulée", none: "pas de CI" })

    function dockerText() {
        if (!project.compose) return "pas de Docker Compose";
        if (Dev.busy === project.name) return "en cours...";
        if (!docker) return "Docker injoignable";
        if (dockerFailed) return `en erreur : ${docker.bad.join(", ")}`;
        return docker.total === 0 ? "aucun conteneur" : `${docker.up}/${docker.total} lancés`;
    }

    height: content.height + 24
    radius: Theme.radius
    color: Theme.raised

    Column {
        id: content
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
        spacing: 6

        Item {
            width: parent.width
            height: 20
            Label { id: title; anchors.verticalCenter: parent.verticalCenter; text: root.project.name; font.bold: true }
            Label {
                anchors { left: title.right; leftMargin: 12; right: parent.right; verticalCenter: parent.verticalCenter }
                horizontalAlignment: Text.AlignRight
                text: root.project.branch || "détaché"
                font.pixelSize: 11
                color: Theme.dim
            }
        }
        DevLine {
            width: parent.width
            icon: "\ue725"
            Label { width: parent.width; height: Math.max(18, implicitHeight); text: root.gitText(); font.pixelSize: 12; wrapMode: Text.Wrap }
        }
        DevLine {
            width: parent.width
            icon: "\uf09b"
            alert: root.ciFailed
            DevLink { text: root.ciStates[root.ci?.state] ?? "CI inconnue"; url: root.ci?.url ?? ""; alert: root.ciFailed }
            DevLink { visible: root.project.url !== null; text: `${root.project.prs} PR`; url: `${root.project.url}/pulls` }
            DevLink { visible: root.project.url !== null; text: `${root.project.issues} issue${root.project.issues > 1 ? "s" : ""}`; url: `${root.project.url}/issues` }
        }
        DevLine {
            width: parent.width
            icon: "\uf308"
            alert: root.dockerFailed
            Label { width: parent.width; height: Math.max(18, implicitHeight); wrapMode: Text.Wrap; text: root.dockerText(); font.pixelSize: 12; color: root.dockerFailed ? Theme.accent : Theme.text }
        }
        Label {
            width: parent.width
            visible: text !== ""
            text: Dev.errors[root.project.name] ?? ""
            font.pixelSize: 11
            color: Theme.accent
            wrapMode: Text.Wrap
            maximumLineCount: 3
        }
        Item { width: 1; height: 2 }
        Flow {
            width: parent.width
            spacing: 8
            DevButton { visible: root.ciFailed; primary: true; text: "Corriger la CI"; onClicked: Dev.run("ci", root.project.name) }
            DevButton { visible: root.dockerFailed; primary: true; text: "Corriger Docker"; onClicked: Dev.run("docker", root.project.name) }
            DevButton { raised: true; text: "Reprendre"; onClicked: Dev.run("resume", root.project.name) }
            DevButton {
                readonly property bool up: root.docker?.up > 0
                visible: root.project.compose === true && root.docker !== null && Dev.busy === ""
                raised: true
                text: up ? "Arrêter Docker" : "Démarrer Docker"
                onClicked: Dev.dockerToggle(root.project.name, !up)
            }
        }
    }
}
