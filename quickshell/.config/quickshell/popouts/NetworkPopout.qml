import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import qs

Item {
    id: root
    required property var bar

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi)?.networks.values.find(n => n.connected) ?? null
    readonly property var addresses: Sys.interfaces.filter(i => /^(en|eth|wl|ww|tun|tap|wg)/.test(i.name))

    implicitWidth: 320
    implicitHeight: column.implicitHeight + 32

    ColumnLayout {
        id: column
        x: 16
        y: 16
        width: parent.width - 32
        spacing: 8

        Label {
            Layout.fillWidth: true
            text: root.wifi?.name ?? (root.addresses.length ? "Wired" : "Not connected")
            font.pixelSize: 15
            font.weight: Font.Bold
            elide: Text.ElideRight
        }
        InfoRow { visible: root.wifi !== null; label: "Signal"; value: Math.round((root.wifi?.signalStrength ?? 0) * 100) + "%" }
        Repeater {
            model: root.addresses
            InfoRow { required property var modelData; label: modelData.name; value: modelData.ip }
        }
        Sparkline { Layout.fillWidth: true; Layout.topMargin: 4; values: Sys.downHistory; ceiling: Math.max(102400, ...Sys.downHistory) }
        RowLayout {
            Label { text: "󰁅 " + Sys.bytes(Sys.down); color: Theme.primary; Layout.fillWidth: true }
            Label { text: "󰁝 " + Sys.bytes(Sys.up); color: Theme.textDim }
        }
        TextButton {
            Layout.fillWidth: true
            Layout.topMargin: 4
            text: "Networks"
            onClicked: {
                Quickshell.execDetached(["kitty", "--title", "KittyNmtui", "sh", "-c", ". ~/.config/nmtui-colors.sh; sleep 0.1; nmtui"]);
                root.bar.dismiss();
            }
        }
    }
}
