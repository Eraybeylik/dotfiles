pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Fill level of the mounted disks; small ones like /boot are left out.
Singleton {
    id: root

    property var list: [] // { path, size, used, part }, sizes in GiB
    readonly property var main: list[0] ?? null

    function refresh(): void { query.running = true; }

    Process {
        id: query
        command: ["df", "-B1", "--output=target,size,used", "-x", "tmpfs", "-x", "devtmpfs", "-x", "efivarfs", "-x", "overlay"]
        stdout: StdioCollector {
            onStreamFinished: root.list = text.trim().split("\n").slice(1)
                .map(l => l.match(/^(.*\S)\s+(\d+)\s+(\d+)$/)).filter(m => m && m[2] > 5e9 && !m[1].startsWith("/run/"))
                .map(m => ({ path: m[1], size: m[2] / 1073741824, used: m[3] / 1073741824, part: m[3] / m[2] }))
        }
    }
}
