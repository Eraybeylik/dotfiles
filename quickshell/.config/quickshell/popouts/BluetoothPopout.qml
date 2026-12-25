import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs

Item {
    id: root
    required property var bar
    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter

    implicitWidth: 320
    implicitHeight: column.implicitHeight + 32

    ColumnLayout {
        id: column
        x: 16
        y: 16
        width: parent.width - 32
        spacing: 8

        QuickTile {
            icon: active ? "󰂯" : "󰂲"
            label: "Bluetooth"
            detail: active ? "on" : "off"
            active: root.adapter?.enabled ?? false
            onToggled: root.adapter.enabled = !root.adapter.enabled
        }
        BluetoothList { Layout.fillWidth: true; visible: root.adapter?.enabled ?? false; bar: root.bar }
    }
}
