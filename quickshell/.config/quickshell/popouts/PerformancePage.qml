import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs

GridLayout {
    id: root

    columns: 2
    columnSpacing: 12
    rowSpacing: 12

    // Asking an Nvidia card keeps it awake, so only while this page is open
    property var gpu: null // { name, load, degrees, used, total, watts }
    property var gpuHistory: []
    Process {
        running: true
        command: ["sh", "-c", "command -v nvidia-smi >/dev/null && exec nvidia-smi --query-gpu=name,utilization.gpu,temperature.gpu,memory.used,memory.total,power.draw --format=csv,noheader,nounits -l 2"]
        stdout: SplitParser {
            onRead: line => {
                const v = line.split(", ");
                if (v.length < 6)
                    return;
                root.gpu = { name: v[0].replace(/NVIDIA |GeForce | Laptop GPU/g, ""), load: v[1] / 100, degrees: Math.round(v[2]), used: v[3] / 1024, total: v[4] / 1024, watts: Number(v[5]) };
                root.gpuHistory = Sys.push(root.gpuHistory, root.gpu.load);
            }
        }
    }

    component Card: Rectangle {
        id: card
        property string icon
        property string title
        property string figure
        default property alias content: inner.data
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 1
        Layout.preferredHeight: 1
        radius: Theme.radius
        color: Theme.card
        ColumnLayout {
            id: inner
            anchors.fill: parent
            anchors.margins: 14
            spacing: 6
            RowLayout {
                spacing: 10
                Label { text: card.icon; font.pixelSize: 17; color: Theme.primary }
                Label { Layout.fillWidth: true; text: card.title; font.weight: Font.Bold; elide: Text.ElideRight }
                Label { text: card.figure; font.pixelSize: 15; font.weight: Font.Bold }
            }
        }
    }
    component Level: ColumnLayout {
        id: level
        property string label
        property string text
        property real part: 0
        Layout.fillWidth: true
        spacing: 5
        InfoRow { label: level.label; value: level.text }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 8
            radius: 4
            color: Theme.track
            Rectangle {
                width: parent.width * Math.min(1, level.part)
                height: 8
                radius: 4
                color: level.part > 0.9 ? Theme.error : Theme.primary
                Behavior on width { Glide {} }
            }
        }
    }

    Card {
        icon: "󰻠"
        title: "Processor"
        figure: Math.round(Sys.cpu * 100) + "%"
        Sparkline { Layout.fillWidth: true; Layout.fillHeight: true; values: Sys.cpuHistory; ceiling: 1 }
        InfoRow { label: "Temperature"; value: Sys.temperature + " °C"; valueColor: Sys.temperature >= 85 ? Theme.error : Theme.text }
    }
    Card {
        icon: "󰢮"
        title: root.gpu?.name ?? "Graphics"
        figure: root.gpu ? Math.round(root.gpu.load * 100) + "%" : ""
        Sparkline { Layout.fillWidth: true; Layout.fillHeight: true; values: root.gpuHistory; ceiling: 1 }
        InfoRow {
            label: root.gpu ? root.gpu.degrees + " °C" + (root.gpu.watts ? "   " + Math.round(root.gpu.watts) + " W" : "") : "No reading"
            value: root.gpu ? root.gpu.used.toFixed(1) + " / " + root.gpu.total.toFixed(1) + " G" : ""
        }
    }
    Card {
        icon: "󰋊"
        title: "Memory and disk"
        Item { Layout.fillHeight: true }
        Level { label: "Memory"; text: Sys.memUsed.toFixed(1) + " / " + Sys.memTotal.toFixed(1) + " G"; part: Sys.memUsed / Sys.memTotal }
        Repeater {
            model: Disks.list.slice(0, 2)
            Level {
                required property var modelData
                label: modelData.path
                text: Math.round(modelData.used) + " / " + Math.round(modelData.size) + " G"
                part: modelData.part
            }
        }
        Item { Layout.fillHeight: true }
    }
    Card {
        function total(n: real): string { return n >= 1073741824 ? (n / 1073741824).toFixed(1) + " G" : Math.round(n / 1048576) + " M"; }
        icon: "󰈀"
        title: "Network"
        figure: Sys.bytes(Sys.down)
        Sparkline { Layout.fillWidth: true; Layout.fillHeight: true; values: Sys.downHistory; ceiling: Math.max(102400, ...Sys.downHistory) }
        InfoRow { label: "󰁝 " + Sys.bytes(Sys.up); value: Sys.lastNet ? "since boot  󰁅 " + parent.parent.total(Sys.lastNet.rx) + "  󰁝 " + parent.parent.total(Sys.lastNet.tx) : "" }
    }
}
