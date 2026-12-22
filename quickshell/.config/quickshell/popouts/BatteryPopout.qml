import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs

Item {
    id: root

    readonly property UPowerDevice battery: UPower.displayDevice
    readonly property var cell: UPower.devices.values.find(d => d.isLaptopBattery) ?? null

    function span(seconds: real): string {
        const h = Math.floor(seconds / 3600), m = Math.round(seconds / 60) % 60;
        return h ? `${h} h ${m} min` : `${m} min`;
    }

    implicitWidth: 330
    implicitHeight: column.implicitHeight + 32

    ColumnLayout {
        id: column
        x: 16
        y: 16
        width: parent.width - 32
        spacing: 8

        RowLayout {
            Label { text: Math.round(root.battery.percentage * 100) + "%"; font.pixelSize: 32; font.weight: Font.Bold; Layout.fillWidth: true }
            Label {
                color: Theme.primary
                text: root.battery.state === UPowerDeviceState.FullyCharged ? "Full"
                    : root.battery.timeToFull > 0 ? root.span(root.battery.timeToFull) + " to full"
                    : root.battery.timeToEmpty > 0 ? root.span(root.battery.timeToEmpty) + " left"
                    : UPower.onBattery ? "On battery" : "Plugged in"
            }
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 8
            radius: 4
            color: Theme.track
            Rectangle { width: parent.width * root.battery.percentage; height: 8; radius: 4; color: UPower.onBattery && root.battery.percentage <= 0.15 ? Theme.error : Theme.primary }
        }
        InfoRow { Layout.topMargin: 4; visible: Math.abs(root.battery.changeRate) > 0.1; label: UPower.onBattery ? "Usage" : "Charging"; value: Math.abs(root.battery.changeRate).toFixed(1) + " W" }
        InfoRow { visible: root.cell?.healthSupported ?? false; label: "Health"; value: Math.round(root.cell?.healthPercentage ?? 0) + "%" }

        RowLayout {
            Layout.topMargin: 4
            spacing: 6
            Repeater {
                model: [[PowerProfile.PowerSaver, "󰌪  Saver"], [PowerProfile.Balanced, "󰗑  Normal"], [PowerProfile.Performance, "󰓅  Fast"]]
                TextButton {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    visible: modelData[0] !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile
                    text: modelData[1]
                    selected: PowerProfiles.profile === modelData[0]
                    onClicked: PowerProfiles.profile = modelData[0]
                }
            }
        }
    }
}
