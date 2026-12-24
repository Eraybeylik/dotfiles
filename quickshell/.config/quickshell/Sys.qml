pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// System numbers and script states shown in the bar, polled once for all monitors.
Singleton {
    id: root

    readonly property string scripts: Quickshell.env("HOME") + "/.config/hypr/scripts"

    property real cpu: 0
    property int temperature: 0
    property real memUsed: 0 // GiB
    property real memTotal: 1
    property real swapUsed: 0
    property var cpuHistory: []

    property var interfaces: [] // { name, ip }
    readonly property var vpn: interfaces.find(i => /^(tun|tap|wg)/.test(i.name)) ?? null
    property real down: 0 // bytes per second
    property real up: 0
    property var downHistory: []

    property int updates: 0
    property string updateList: ""
    property bool caps: false
    property bool caffeine: false
    property string caffeineTime: "" // "since 14:10" or "until 16:00"
    property bool nightLight: false
    property bool ebook: false
    property bool performance: false

    // Width of the frame on a screen: a fullscreen window covers it
    function inset(screen: ShellScreen): int {
        const windows = Hyprland.monitorFor(screen)?.activeWorkspace?.toplevels.values ?? [];
        return windows.some(t => t.wayland?.fullscreen) ? 0 : Theme.frame;
    }
    function push(list: var, value: real): var {
        return [...list, value].slice(-40);
    }
    function bytes(n: real): string {
        return n >= 1048576 ? (n / 1048576).toFixed(1) + " MB/s" : Math.round(n / 1024) + " KB/s";
    }
    function refreshToggles(): void { toggles.running = true; }
    function refreshUpdates(): void { updateCheck.running = true; }

    IpcHandler {
        target: "status"
        function refresh(): void { root.refreshToggles(); }
        function caps(): void { capsCheck.running = true; }
        function updates(): void { root.refreshUpdates(); }
    }

    FileView { id: stat; path: "/proc/stat"; blockLoading: true }
    FileView { id: meminfo; path: "/proc/meminfo"; blockLoading: true }
    FileView { id: netdev; path: "/proc/net/dev"; blockLoading: true }
    FileView { id: temp; path: ""; blockLoading: true; printErrors: false }

    // hwmon numbers change between boots, so look the CPU sensor up by name
    Process {
        running: true
        command: ["sh", "-c", "grep -lE '^(k10temp|coretemp)$' /sys/class/hwmon/*/name | head -1"]
        stdout: StdioCollector { onStreamFinished: if (text) temp.path = text.trim().replace(/name$/, "temp1_input") }
    }

    property var lastCpu: null
    property var lastNet: null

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
                root.cpu = 1 - (idle - root.lastCpu.idle) / (total - root.lastCpu.total);
            root.lastCpu = { total, idle };
            root.cpuHistory = root.push(root.cpuHistory, root.cpu);

            if (temp.path) {
                temp.reload();
                root.temperature = Math.round(Number(temp.text()) / 1000);
            }

            meminfo.reload();
            const mem = {};
            for (const line of meminfo.text().split("\n")) {
                const m = line.match(/^(\w+):\s+(\d+)/);
                if (m) mem[m[1]] = m[2] / 1048576;
            }
            root.memTotal = mem.MemTotal;
            root.memUsed = mem.MemTotal - mem.MemAvailable;
            root.swapUsed = mem.SwapTotal - mem.SwapFree;

            // Physical links only, or VPN and VM traffic counts twice
            netdev.reload();
            let rx = 0, tx = 0;
            for (const line of netdev.text().split("\n")) {
                const m = line.match(/^\s*(en|eth|wl|ww)\w*:\s*(.+)/);
                if (!m) continue;
                const v = m[2].split(/\s+/).map(Number);
                rx += v[0];
                tx += v[8];
            }
            const now = Date.now();
            if (root.lastNet) {
                const s = (now - root.lastNet.now) / 1000;
                root.down = Math.max(0, (rx - root.lastNet.rx) / s);
                root.up = Math.max(0, (tx - root.lastNet.tx) / s);
            }
            root.lastNet = { now, rx, tx };
            root.downHistory = root.push(root.downHistory, root.down);
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: addresses.running = true
    }
    Process {
        id: addresses
        command: ["ip", "-j", "-4", "addr"]
        stdout: StdioCollector {
            onStreamFinished: root.interfaces = JSON.parse(text || "[]").filter(i => i.addr_info?.length).map(i => ({ name: i.ifname, ip: i.addr_info[0].local }))
        }
    }

    Timer {
        interval: 1800000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshUpdates()
    }
    Process {
        id: updateCheck
        command: [root.scripts + "/updates.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                const r = JSON.parse(text || "{}");
                root.updates = Number(r.text || 0);
                root.updateList = r.tooltip ?? "";
            }
        }
    }

    // The Caps Lock shortcut in keybinds.lua calls `qs ipc call status caps`
    Process {
        id: capsCheck
        running: true
        command: ["sh", "-c", "cat /sys/class/leds/*::capslock/brightness 2>/dev/null | grep -qx 1 && echo on"]
        stdout: StdioCollector { onStreamFinished: root.caps = text.trim() === "on" }
    }

    // caffeine.sh, screen-filter.sh and performance.sh call `qs ipc call status refresh` after a change
    Process {
        id: toggles
        running: true
        command: ["sh", "-c", 'cd "$0"; ./caffeine.sh status; ./screen-filter.sh status warm; ./screen-filter.sh status grayscale; ./performance.sh status', root.scripts]
        stdout: StdioCollector {
            onStreamFinished: {
                const states = text.trim().split("\n").map(l => JSON.parse(l));
                const on = states.map(s => s.class === "active");
                root.caffeine = on[0];
                root.nightLight = on[1];
                root.ebook = on[2];
                root.performance = on[3];
                root.caffeineTime = states[0].detail;
            }
        }
    }

    // 0..1. The script keeps the external monitor in step; only the last value of a drag is applied
    property real brightness: 1
    property real wantedBrightness: -1
    function setBrightness(v: real): void {
        brightness = wantedBrightness = Math.max(0.05, v);
        if (!brightnessSet.running)
            brightnessSet.running = true;
    }
    Process {
        id: brightnessSet
        onStarted: root.wantedBrightness = -1
        command: [root.scripts + "/brightness.sh", "set", Math.round(root.brightness * 100)]
        onExited: if (root.wantedBrightness >= 0) running = true
    }
    Process {
        running: true
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector { onStreamFinished: root.brightness = parseInt(text.split(",")[3]) / 100 }
    }
}
