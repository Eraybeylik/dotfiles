import QtQuick
import QtQuick.Layouts
import Quickshell
import qs

RowLayout {
    id: root
    signal open(string page)

    spacing: 12
    SystemClock { id: clock; precision: SystemClock.Minutes }

    ColumnLayout {
        Layout.preferredWidth: 240
        Layout.maximumWidth: 240
        Layout.fillHeight: true
        spacing: 12

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 92
            radius: Theme.radius
            color: Theme.card
            Greeting { anchors.fill: parent; anchors.margins: 14 }
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 84
            radius: Theme.radius
            color: weatherMouse.containsMouse ? Theme.hover : Theme.card
            Behavior on color { ColorFade { duration: Theme.fadeFast } }
            Ripple { area: weatherMouse; radius: Theme.radius }
            RowLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 14
                Label { text: Weather.now?.look.glyph ?? "󰖐"; font.pixelSize: 38; color: Weather.now ? Theme.primary : Theme.outline }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Label { text: Weather.now ? Weather.now.degrees + "°" : Weather.place ? "..." : "Weather"; font.pixelSize: 20; font.weight: Font.Bold }
                    Label { Layout.fillWidth: true; text: Weather.now ? Weather.now.look.text : Weather.failed ? "No connection" : Weather.place ? "" : "Choose a city"; elide: Text.ElideRight; color: Theme.outline }
                }
            }
            MouseArea { id: weatherMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.open("weather") }
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Theme.radius
            color: Theme.card
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 6
                Label { text: "Timers"; font.pixelSize: 11; color: Theme.outline }
                Repeater {
                    model: Timers.list.slice(0, 3)
                    RowLayout {
                        required property var modelData
                        Label { Layout.fillWidth: true; text: modelData.label; textFormat: Text.PlainText; elide: Text.ElideRight }
                        Label { text: Timers.left(modelData.end); color: Theme.primary }
                        IconButton { implicitWidth: 22; implicitHeight: 22; radius: 7; iconSize: 13; icon: "󰅖"; onClicked: Timers.cancel(modelData) }
                    }
                }
                Label { visible: Timers.list.length === 0; Layout.fillWidth: true; text: "None. Type 10m tea in the menu to start one."; wrapMode: Text.Wrap; font.pixelSize: 12; color: Theme.outline }
                Item { Layout.fillHeight: true }
            }
        }
    }

    Rectangle {
        Layout.preferredWidth: 302
        Layout.maximumWidth: 302
        Layout.fillHeight: true
        radius: Theme.radius
        color: Theme.card
        clip: true
        Calendar { anchors.centerIn: parent; today: clock.date }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 12
        Media { active: true; Layout.fillWidth: true; Layout.fillHeight: true }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 128
            radius: Theme.radius
            color: ringMouse.containsMouse ? Theme.hover : Theme.card
            Behavior on color { ColorFade { duration: Theme.fadeFast } }
            Ripple { area: ringMouse; radius: Theme.radius }
            Row {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 3
                spacing: 20
                Ring { icon: "󰻠"; value: Sys.cpu; text: Math.round(Sys.cpu * 100) + "%"; label: "CPU" }
                Ring { icon: "󰍛"; value: Sys.memUsed / Sys.memTotal; text: Math.round(100 * Sys.memUsed / Sys.memTotal) + "%"; label: "Memory" }
                Ring { icon: "󰋊"; value: Disks.main?.part ?? 0; text: Math.round(100 * (Disks.main?.part ?? 0)) + "%"; label: "Disk"; color: value > 0.9 ? Theme.error : Theme.primary }
            }
            MouseArea { id: ringMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.open("performance") }
        }
    }
}
