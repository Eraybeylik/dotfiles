import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs

ColumnLayout {
    id: root
    required property var bar
    readonly property var devices: Bluetooth.devices.values.filter(d => d.paired).sort((a, b) => b.connected - a.connected)

    spacing: 4

    Label { visible: root.devices.length === 0; Layout.margins: 12; text: "No paired devices"; color: Theme.outline }
    Repeater {
        model: ScriptModel { values: root.devices }
        Rectangle {
            id: row
            required property BluetoothDevice modelData
            Layout.fillWidth: true
            implicitHeight: 36
            radius: 10
            color: mouse.containsMouse ? Theme.hover : "transparent"
            Ripple { area: mouse }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 10
                Label { text: /head|audio/.test(row.modelData.icon) ? "󰋋" : /mouse/.test(row.modelData.icon) ? "󰍽" : /keyboard/.test(row.modelData.icon) ? "󰌌" : /phone/.test(row.modelData.icon) ? "󰄜" : "󰂯"; font.pixelSize: 16; color: row.modelData.connected ? Theme.primary : Theme.outline }
                Label { Layout.fillWidth: true; text: row.modelData.name; textFormat: Text.PlainText; elide: Text.ElideRight; color: row.modelData.connected ? Theme.primary : Theme.text }
                Label {
                    font.pixelSize: 11
                    color: Theme.outline
                    text: row.modelData.state === BluetoothDeviceState.Connecting ? "..." : row.modelData.connected ? (row.modelData.batteryAvailable ? Math.round(row.modelData.battery * 100) + "%" : "connected") : ""
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: row.modelData.connected ? row.modelData.disconnect() : row.modelData.connect()
            }
        }
    }
    TextButton {
        Layout.fillWidth: true
        text: "Add a device"
        onClicked: { Quickshell.execDetached(["blueman-manager"]); root.bar.dismiss(); }
    }
}
