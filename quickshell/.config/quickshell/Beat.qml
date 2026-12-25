pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Five levels that follow the music for the bar, one cava for all monitors.
Singleton {
    id: root
    property var levels: [0, 0, 0, 0, 0]
    signal tick // with every reading, also in silence

    Process {
        running: Players.playing && !Sys.performance
        command: ["sh", "-c", `printf '[general]\nbars = 5\nframerate = 15\n[output]\nmethod = raw\nraw_target = /dev/stdout\ndata_format = ascii\nascii_max_range = 100\nchannels = mono\n' | exec cava -p /dev/stdin`]
        stdout: SplitParser { onRead: line => { root.levels = line.split(";").slice(0, 5).map(Number); root.tick(); } }
        onRunningChanged: if (!running) root.levels = [0, 0, 0, 0, 0]
    }
}
