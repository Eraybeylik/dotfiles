import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import qs

// Every Wi-Fi network around: connect, enter a password, disconnect.
FocusScope {
    id: root

    readonly property WifiDevice device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    // Bars instead of exact strength, or the rows would never stand still
    readonly property var networks: (device?.networks.values ?? []).filter(n => n.name)
        .sort((a, b) => b.connected - a.connected || b.known - a.known || bars(b) - bars(a) || a.name.localeCompare(b.name))
    property string opened: "" // the network that asks for a password or offers to disconnect
    property string notice: ""
    readonly property string hint: opened ? "Enter confirm   Esc back" : "Enter connect   Tab next page   Esc close"

    function bars(n: var): int { return Math.min(3, Math.floor(n.signalStrength * 4)); }
    function back(): bool {
        if (!opened)
            return false;
        opened = "";
        list.forceActiveFocus();
        return true;
    }
    function choose(n: var): void {
        const personal = [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(n.security);
        notice = "";
        if (n.connected && opened === n.name) {
            n.disconnect();
            back();
        } else if (n.connected || (personal && !n.known)) {
            opened === n.name ? back() : opened = n.name;
        } else if (n.known || n.security === WifiSecurityType.Open) {
            back();
            n.connect();
        } else { // school and work networks need more than a password
            Quickshell.execDetached(["nm-connection-editor", "--create", "--type=802-11-wireless"]);
            Nets.open = false;
        }
    }

    implicitHeight: list.implicitHeight
    Component.onCompleted: if (device) device.scannerEnabled = true
    Component.onDestruction: if (device) device.scannerEnabled = false
    onDeviceChanged: if (device) device.scannerEnabled = true

    NetList {
        id: list
        anchors.fill: parent
        empty: !Networking.wifiEnabled ? "Wi-Fi is off" : root.device ? "Searching..." : "No Wi-Fi device"
        rows: root.networks
        key: "name"
        Keys.onReturnPressed: if (currentItem) root.choose(currentItem.modelData)
        Keys.onEnterPressed: if (currentItem) root.choose(currentItem.modelData)

        delegate: NetRow {
            id: row
            required property WifiNetwork modelData
            required property int index
            width: list.width
            icon: ["󰤟", "󰤢", "󰤥", "󰤨"][root.bars(modelData)]
            name: modelData.name
            detail: (modelData.security === WifiSecurityType.Open ? "Open" : WifiSecurityType.toString(modelData.security)) + "   " + Math.round(modelData.signalStrength * 100) + "%"
            status: modelData.stateChanging ? "connecting..." : modelData.connected ? "connected" : modelData.known ? "saved" : modelData.security === WifiSecurityType.Open ? "" : "󰌾"
            active: modelData.connected
            selected: ListView.isCurrentItem
            open: root.opened === modelData.name
            onHovered: at => { if (!root.opened) list.hover(index, at); }
            onChosen: { list.mark(index); root.choose(modelData); }
            drawer: modelData.connected ? leave : password

            Connections {
                target: row.modelData
                function onConnectionFailed(reason: int): void {
                    root.notice = `${row.modelData.name}: ` + (reason === ConnectionFailReason.NoSecrets || reason === ConnectionFailReason.WifiAuthTimeout ? "wrong password?" : "could not connect");
                    if (reason === ConnectionFailReason.NoSecrets && row.modelData.security !== WifiSecurityType.Open) {
                        list.mark(row.index);
                        root.opened = row.modelData.name;
                    }
                }
            }
            Component {
                id: password
                RowLayout {
                    spacing: 8
                    function send(): void {
                        if (!field.text)
                            return;
                        root.notice = "";
                        row.modelData.connectWithPsk(field.text);
                        root.back();
                    }
                    Field { id: field; Layout.fillWidth: true; secret: true; hint: "Password"; onSubmitted: parent.send(); Component.onCompleted: grab() }
                    TextButton { text: "Connect"; selected: true; implicitHeight: 38; onClicked: parent.send() }
                }
            }
            Component {
                id: leave
                RowLayout {
                    TextButton { Layout.fillWidth: true; text: "Disconnect"; onClicked: root.choose(row.modelData) }
                }
            }
        }
    }
}
