import QtQuick
import Quickshell.Io

// Bars that follow the sound, read from cava while `active`.
Row {
    id: root

    property bool active: false
    property int count: 64
    property var levels: []

    spacing: 4

    Process {
        running: root.active
        command: ["sh", "-c", `printf '[general]\nbars = ${root.count}\nframerate = 30\n[output]\nmethod = raw\nraw_target = /dev/stdout\ndata_format = ascii\nascii_max_range = 100\nchannels = mono\n' | exec cava -p /dev/stdin`]
        stdout: SplitParser { onRead: line => root.levels = line.split(";") }
        onRunningChanged: if (!running) root.levels = []
    }
    Repeater {
        model: root.count
        Rectangle {
            required property int index
            anchors.bottom: parent.bottom
            width: (root.width - (root.count - 1) * root.spacing) / root.count
            height: Math.max(4, root.height * (Number(root.levels[index]) || 0) / 100)
            radius: width / 2
            color: Theme.primary
            opacity: 0.35 + 0.65 * height / root.height
        }
    }
}
