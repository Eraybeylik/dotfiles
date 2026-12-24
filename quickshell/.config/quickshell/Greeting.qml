import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// The penguin says hello and how long the computer has been running.
RowLayout {
    id: root

    spacing: 14
    SystemClock { id: clock; precision: SystemClock.Minutes }
    FileView { id: uptime; path: "/proc/uptime"; blockLoading: true }

    PixelArt {
        id: penguin
        property bool blink: false
        source: Qt.resolvedUrl("sprites/penguin.png")
        cell: Qt.size(12, 12)
        factor: 5
        Layout.preferredWidth: width
        Layout.preferredHeight: height
        frame: blink ? 3 : 0
        Timer { interval: penguin.blink ? 140 : 2500 + Math.random() * 3000; running: true; repeat: true; onTriggered: penguin.blink = !penguin.blink }
    }
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2
        Label {
            readonly property int hour: clock.hours
            Layout.fillWidth: true
            text: (hour < 5 ? "Good night" : hour < 12 ? "Good morning" : hour < 18 ? "Good afternoon" : "Good evening") + ", " + Quickshell.env("USER")
            font.pixelSize: 15
            font.weight: Font.Bold
            wrapMode: Text.Wrap
        }
        Label {
            color: Theme.outline
            text: {
                clock.minutes; // refresh every minute
                uptime.reload();
                const m = Math.floor(Number(uptime.text().split(" ")[0]) / 60);
                return "up " + (m >= 60 ? Math.floor(m / 60) + " h " : "") + m % 60 + " min";
            }
        }
    }
}
