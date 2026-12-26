pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Saved connections, read and changed with nmcli. The Wi-Fi networks around come from
// Quickshell.Networking, which also keeps passwords off the command line.
// Also holds the state of the network window, so the bar and the menu can open it.
Singleton {
    id: root

    property bool open: false
    property string page: "wifi"
    readonly property var pages: [
        { id: "wifi", name: "Networks", glyph: "󰖩" },
        { id: "saved", name: "Saved", glyph: "󰆓" },
        { id: "device", name: "This computer", glyph: "󰌢" }
    ]
    function show(name: string): void {
        page = name;
        open = true;
    }

    // ---- profiles ----
    readonly property var kinds: ({
        "802-11-wireless": { name: "Wi-Fi", glyph: "󰖩" },
        "802-3-ethernet": { name: "Wired", glyph: "󰈀" },
        "vpn": { name: "VPN", glyph: "󰦝" },
        "wireguard": { name: "WireGuard", glyph: "󰦝" }
    })
    property var profiles: [] // { uuid, name, kind, glyph, vpn, auto, active, used }, active and last used first

    function load(): void {
        nmcli(["-t", "-f", "UUID,TYPE,AUTOCONNECT,ACTIVE,TIMESTAMP,NAME", "connection", "show"], (ok, text) => {
            if (!ok)
                return;
            profiles = text.split("\n").map(fields).filter(f => kinds[f[1]]).map(f => ({
                uuid: f[0],
                name: f[5],
                kind: kinds[f[1]].name,
                glyph: kinds[f[1]].glyph,
                vpn: kinds[f[1]].glyph === "󰦝",
                auto: f[2] === "yes",
                active: f[3] === "yes",
                used: Number(f[4])
            })).sort((a, b) => b.active - a.active || b.used - a.used);
        });
    }
    // nmcli -t separates with ":" and puts a backslash before a ":" that belongs to a value
    function fields(line: string): var {
        return line.replace(/\\(.)|:/g, (all, escaped) => escaped ?? "\0").split("\0");
    }

    // done(ok, text): the output, or the error message when it failed
    function nmcli(args: var, done: var): void { run(["nmcli", ...args], done); }
    function run(command: var, done: var): void {
        task.createObject(root, { command, done }).running = true;
    }
    Component {
        id: task
        Process {
            id: process
            property var done
            property int code: 0
            property int left: 3 // exit and both streams, in any order
            function finish(): void {
                if (--left)
                    return;
                const text = code === 0 ? out.text : err.text || out.text;
                done(code === 0, text.replace(/^Error: /, "").replace(/\n$/, ""));
                destroy();
            }
            environment: ({ LC_ALL: "C.UTF-8" })
            stdout: StdioCollector { id: out; onStreamFinished: process.finish() }
            stderr: StdioCollector { id: err; onStreamFinished: process.finish() }
            onExited: exitCode => { code = exitCode; finish(); }
        }
    }

    // Changes made elsewhere show up while the window is open
    onOpenChanged: if (open) load()
    Process {
        running: root.open
        command: ["nmcli", "monitor"]
        stdout: SplitParser { onRead: changed.restart() }
    }
    Timer { id: changed; interval: 300; onTriggered: root.load() }
}
