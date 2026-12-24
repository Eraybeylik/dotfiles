import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import qs

ColumnLayout {
    id: root

    readonly property WifiDevice device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var networks: (device?.networks.values ?? []).filter(n => n.name)
        .sort((a, b) => b.connected - a.connected || b.known - a.known || b.signalStrength - a.signalStrength).slice(0, 8)
    property string asking: "" // network waiting for a password

    spacing: 4
    Component.onCompleted: if (device) device.scannerEnabled = true
    Component.onDestruction: if (device) device.scannerEnabled = false

    Label { visible: root.networks.length === 0; Layout.margins: 12; text: Networking.wifiEnabled ? "Searching..." : "Wi-Fi is off"; color: Theme.outline }

    Repeater {
        model: ScriptModel { values: root.networks }
        ColumnLayout {
            id: row
            required property WifiNetwork modelData
            readonly property bool open: modelData.security === WifiSecurityType.Open
            readonly property bool personal: [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(modelData.security)
            spacing: 4

            Rectangle {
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
                    Label { text: ["󰤟", "󰤢", "󰤥", "󰤨"][Math.min(3, Math.floor(row.modelData.signalStrength * 4))]; font.pixelSize: 16; color: row.modelData.connected ? Theme.primary : Theme.outline }
                    Label { Layout.fillWidth: true; text: row.modelData.name; textFormat: Text.PlainText; elide: Text.ElideRight; color: row.modelData.connected ? Theme.primary : Theme.text }
                    Label { font.pixelSize: 11; color: Theme.outline; text: row.modelData.stateChanging ? "..." : row.modelData.connected ? "connected" : row.modelData.known ? "saved" : row.open ? "open" : "󰌾" }
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const n = row.modelData;
                        if (n.connected)
                            n.disconnect();
                        else if (n.known || row.open)
                            n.connect();
                        else if (row.personal)
                            root.asking = root.asking === n.name ? "" : n.name;
                        else // school/work networks need more than a password
                            Quickshell.execDetached(["nm-connection-editor"]);
                    }
                }
            }
            TextField {
                Layout.fillWidth: true
                visible: root.asking === row.modelData.name
                onVisibleChanged: if (visible) forceActiveFocus()
                placeholderText: "Password, then Enter"
                placeholderTextColor: Theme.outline
                echoMode: TextInput.Password
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 13
                leftPadding: 12
                background: Rectangle { implicitHeight: 34; radius: 10; color: Theme.card; border.width: 1; border.color: Theme.primary }
                onAccepted: {
                    row.modelData.connectWithPsk(text);
                    text = "";
                    root.asking = "";
                }
            }
        }
    }
}
