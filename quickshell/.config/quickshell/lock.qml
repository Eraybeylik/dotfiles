import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Services.UPower
import Quickshell.Wayland

// Lock screen: a program of its own, so nothing that happens to the bar touches it.
// Start it with hypr/scripts/lock.sh, which falls back to hyprlock when this one
// ends with an error.
ShellRoot {
    id: root

    property string password: ""
    property string message: ""
    property bool failed: false // the last answer was wrong, until the next key
    property bool leaving: false
    readonly property bool checking: pam.active
    readonly property string user: Quickshell.env("USER")
    readonly property string host: hostFile.text().trim() || "arch"

    signal typed
    signal rejected

    function type(text: string): void {
        if (text === password)
            return;
        failed = false;
        message = "";
        password = text;
        typed();
    }
    function submit(): void {
        if (!password || checking || leaving)
            return;
        message = "";
        if (!pam.start())
            Qt.exit(1);
    }

    // An edited file must never reload the screen that guards the session
    Component.onCompleted: Quickshell.watchFiles = false

    PamContext {
        id: pam
        config: "login"
        onPamMessage: {
            if (responseRequired)
                respond(root.password);
            else if (message)
                root.message = message;
        }
        onCompleted: result => {
            root.password = "";
            if (result === PamResult.Success) {
                root.leaving = true;
                unlock.start();
                return;
            }
            // Exiting does not unlock: hyprlock takes over
            if (result === PamResult.Error)
                Qt.exit(1);
            root.failed = true;
            root.rejected();
        }
    }
    Timer {
        id: unlock
        interval: 440 // the closing animation
        onTriggered: {
            lock.locked = false; // before quitting, or the session stays locked
            Qt.quit();
        }
    }
    // ---- what the terminal shows ----
    FileView { id: osFile; path: "/etc/os-release"; blockLoading: true }
    FileView { id: hostFile; path: "/etc/hostname"; blockLoading: true; printErrors: false }
    FileView { id: uptimeFile; path: "/proc/uptime"; blockLoading: true }
    FileView { id: wallpaper; path: Quickshell.env("HOME") + "/.cache/last_wallpaper"; blockLoading: true; printErrors: false }
    readonly property string picture: wallpaper.text().trim()
    property string uptime: ""
    property string waiting: "none"
    property string cpu: ""
    property string memory: ""
    property var lastCpu: null
    property bool caps: false

    Timer {
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            uptimeFile.reload();
            const minutes = Math.floor(parseFloat(uptimeFile.text()) / 60);
            root.uptime = (minutes >= 60 ? Math.floor(minutes / 60) + " h " : "") + minutes % 60 + " min";
            count.running = true;
        }
    }
    Process {
        id: count
        command: ["sh", "-c", 'apps=$(timeout 2 qs ipc call notifications summary) && echo "ok$apps"']
        stdout: StdioCollector { onStreamFinished: if (text.startsWith("ok")) root.waiting = text.slice(2).trim() || "none" }
    }

    function meter(part: real): string {
        const full = Math.round(part * 12);
        return "█".repeat(full) + "░".repeat(12 - full) + " " + Math.round(part * 100) + "%";
    }
    FileView { id: stat; path: "/proc/stat"; blockLoading: true }
    FileView { id: meminfo; path: "/proc/meminfo"; blockLoading: true }
    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            stat.reload();
            const f = stat.text().split("\n")[0].split(/\s+/).slice(1, 9).map(Number);
            const total = f.reduce((a, b) => a + b, 0), idle = f[3] + f[4];
            if (root.lastCpu && total > root.lastCpu.total)
                root.cpu = root.meter(1 - (idle - root.lastCpu.idle) / (total - root.lastCpu.total));
            root.lastCpu = { total, idle };
            meminfo.reload();
            const kib = name => Number(meminfo.text().match(new RegExp(`^${name}:\\s+(\\d+)`, "m"))[1]);
            root.memory = root.meter(1 - kib("MemAvailable") / kib("MemTotal"));
        }
    }
    Timer { interval: 400; running: true; repeat: true; triggeredOnStart: true; onTriggered: capsCheck.running = true }
    Process {
        id: capsCheck
        command: ["sh", "-c", "cat /sys/class/leds/*::capslock/brightness 2>/dev/null | grep -qx 1 && echo on"]
        stdout: StdioCollector { onStreamFinished: root.caps = text.trim() === "on" }
    }

    readonly property var battery: UPower.displayDevice
    readonly property var facts: [
        { name: "os", value: osFile.text().match(/^PRETTY_NAME="?([^"\n]*)/m)?.[1] ?? "Linux" },
        { name: "wm", value: "Hyprland" },
        { name: "uptime", value: uptime },
        { name: "battery", value: battery.isLaptopBattery ? Math.round(battery.percentage * 100) + "%" + (UPower.onBattery ? "" : ", plugged in") : "none" },
        { name: "cpu", value: cpu || meter(0) },
        { name: "memory", value: memory },
        { name: "notifications", value: waiting }
    ]

    SystemClock { id: clock; precision: SystemClock.Minutes }

    WlSessionLock {
        id: lock
        locked: true
        // Refused or ended by the compositor
        onLockStateChanged: if (!locked && !root.leaving) Qt.exit(1)

        WlSessionLockSurface {
            id: surface
            color: Theme.surface

            LockView { anchors.fill: parent; session: root; now: clock.date }
        }
    }
}
