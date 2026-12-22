import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs

// The five programs using the most `kind` (cpu or memory), processes of one program added up.
ColumnLayout {
    id: root
    required property string kind
    property var rows: []

    spacing: 6

    Process {
        id: query
        running: true
        // top needs a second sample: its first one shows averages since boot
        command: root.kind === "cpu"
            ? ["sh", "-c", "LC_ALL=C top -b -d 1 -n 2 -w 200 | awk -v n=\"$(nproc)\" '/^top -/ {s++} s == 2 && $1 ~ /^[0-9]+$/ && $12 != \"top\" {a[$12] += $9} END {for (p in a) print a[p] / n \"\\t\" p}' | sort -rn | head -5"]
            // Private memory only: resident size counts shared pages once per process
            : ["sh", "-c", "cat /proc/[0-9]*/status 2>/dev/null | awk '/^Name:/ {n = $0; sub(/^Name:[ \\t]*/, \"\", n)} /^RssAnon:/ {a[n] += $2} END {for (p in a) print a[p] \"\\t\" p}' | sort -rn | head -5"]
        stdout: StdioCollector {
            onStreamFinished: root.rows = text.trim().split("\n").filter(l => l).map(l => {
                const [value, name] = l.split("\t");
                return { name, value: Number(value) };
            })
        }
    }
    Timer { interval: 3000; running: true; repeat: true; onTriggered: query.running = true }

    Label { text: "Top programs"; font.pixelSize: 11; color: Theme.outline }
    Repeater {
        model: 5 // fixed, so the panel does not jump while the first answer is on its way
        InfoRow {
            required property int index
            readonly property var row: root.rows[index] ?? null
            label: row?.name ?? " "
            value: !row ? "" : root.kind === "cpu" ? row.value.toFixed(1) + "%" : row.value >= 1048576 ? (row.value / 1048576).toFixed(1) + " G" : Math.round(row.value / 1024) + " M"
        }
    }
}
