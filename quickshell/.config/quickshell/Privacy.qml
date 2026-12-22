pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pipewire

// Who is using the microphone, the camera or the screen right now (program names).
Singleton {
    id: root

    readonly property var microphone: names(links.filter(l => l.target.type === PwNodeType.AudioInStream && l.source.type === PwNodeType.AudioSource))
    readonly property var camera: cameraOpen ? unique([...holders, ...names(videoLinks.filter(l => fromCamera(l)))], "Unknown program") : []
    readonly property var screen: {
        const shared = names(videoLinks.filter(l => !fromCamera(l)));
        return shared.length ? shared : recording ? ["Screen recorder"] : [];
    }

    readonly property var links: Pipewire.linkGroups.values.filter(l => l.source && l.target)
    readonly property var videoLinks: links.filter(l => l.source.type === PwNodeType.VideoSource)
    PwObjectTracker { objects: root.links.map(l => l.target) }

    function fromCamera(link: var): bool { return /^(v4l2|libcamera)_/.test(link.source.name); }
    function names(list: var): var {
        return list.length ? unique(list.map(l => l.target.properties["application.name"] || l.target.properties["application.process.binary"] || l.target.name), "") : [];
    }
    function unique(list: var, fallback: string): var {
        const found = [...new Set(list.filter(n => n))];
        return found.length ? found : fallback ? [fallback] : [];
    }

    // ---- screen: recorders that do not go through the desktop portal ----
    // Only whole monitors: the workspace map itself counts as window capture.
    property int casts: 0
    property bool recording: false
    onCastsChanged: casts > 0 ? lasting.start() : (lasting.stop(), recording = false)
    Timer { id: lasting; interval: 1000; onTriggered: root.recording = true } // not for screenshots
    Connections {
        target: Hyprland
        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "screencast" && event.data.endsWith(",monitor"))
                root.casts = Math.max(0, root.casts + (event.data.startsWith("1") ? 1 : -1));
        }
    }

    // ---- camera: the driver counts who has it open ----
    property bool cameraOpen: false
    property bool seen: false
    property var holders: []
    FileView { id: users; path: "/sys/module/uvcvideo/refcnt"; blockLoading: true; printErrors: false }
    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            users.reload();
            const open = parseInt(users.text()) > 0;
            // Twice in a row: some programs only check for a camera every few seconds
            if (open && root.seen)
                who.running = true;
            else if (!open)
                root.cameraOpen = false;
            root.seen = open;
        }
    }
    Process {
        id: who
        command: ["sh", "-c", "for p in $(fuser /dev/video* 2>/dev/null); do cat /proc/$p/comm; done | sort -u"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.holders = text.split("\n").filter(n => n && n !== "pipewire" && n !== "wireplumber");
                root.cameraOpen = root.seen;
            }
        }
    }
}
