import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Pipewire
import qs

// Quick settings and notification history.
Item {
    id: root
    required property var bar
    property string page: "" // "", wifi, bluetooth

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi)?.networks.values.find(n => n.connected) ?? null
    readonly property var headset: Bluetooth.devices.values.find(d => d.connected) ?? null
    readonly property bool airplane: !Networking.wifiEnabled && !(adapter?.enabled ?? false)

    function show(name: string): void {
        page = page === name ? "" : name;
        if (page)
            bar.pinned = true; // lists need the keyboard and time to read
    }

    implicitWidth: 400
    implicitHeight: column.implicitHeight + 32
    Component.onCompleted: Notifs.panelOpen = true
    Component.onDestruction: Notifs.panelOpen = false

    SystemClock { id: clock; precision: SystemClock.Minutes }
    FileView { id: uptime; path: "/proc/uptime"; blockLoading: true }

    ColumnLayout {
        id: column
        x: 16
        y: 16
        width: parent.width - 32
        spacing: 10

        RowLayout {
            spacing: 14
            PixelArt {
                id: penguin
                property bool blink: false
                source: Qt.resolvedUrl("../sprites/penguin.png")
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
                    text: (hour < 5 ? "Good night" : hour < 12 ? "Good morning" : hour < 18 ? "Good afternoon" : "Good evening") + ", " + Quickshell.env("USER")
                    font.pixelSize: 15
                    font.weight: Font.Bold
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
            IconButton { icon: "󰌾"; onClicked: { root.bar.dismiss(); MenuItems.run(MenuItems.scripts + "/lock.sh"); } }
            IconButton { icon: "󰐥"; onClicked: { root.bar.dismiss(); Quickshell.execDetached(["qs", "ipc", "call", "power", "toggle", "lock"]); } }
        }

        GridLayout {
            columns: 2
            columnSpacing: 8
            rowSpacing: 8
            QuickTile {
                icon: active ? "󰤨" : "󰤭"
                label: "Wi-Fi"
                detail: !active ? "off" : root.wifi?.name ?? "not connected"
                active: Networking.wifiEnabled
                expandable: true
                onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
                onExpanded: root.show("wifi")
            }
            QuickTile {
                icon: active ? "󰂯" : "󰂲"
                label: "Bluetooth"
                detail: !active ? "off" : root.headset?.name ?? "on"
                active: root.adapter?.enabled ?? false
                expandable: true
                onToggled: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
                onExpanded: root.show("bluetooth")
            }
            QuickTile {
                icon: active ? "󰂛" : "󰂚"
                label: "Do not disturb"
                active: Notifs.dnd
                onToggled: Notifs.dnd = !Notifs.dnd
            }
            QuickTile {
                icon: "󰖔"
                label: "Night light"
                active: Sys.nightLight
                onToggled: Quickshell.execDetached([Sys.scripts + "/screen-filter.sh", "warm"])
            }
            QuickTile {
                icon: active ? "󰅶" : "󰒲"
                label: "Caffeine"
                active: Sys.caffeine
                onToggled: Quickshell.execDetached([Sys.scripts + "/caffeine.sh", "toggle"])
            }
            QuickTile {
                icon: "󰀝"
                label: "Airplane mode"
                active: root.airplane
                onToggled: {
                    const on = root.airplane;
                    Networking.wifiEnabled = on;
                    if (root.adapter)
                        root.adapter.enabled = on;
                }
            }
        }

        RowLayout {
            readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
            spacing: 8
            IconButton { icon: parent.audio?.muted ? "󰝟" : "󰕾"; onClicked: parent.audio.muted = !parent.audio.muted }
            Slider { Layout.fillWidth: true; value: parent.audio?.volume ?? 0; dim: parent.audio?.muted ?? true; onMoved: v => parent.audio.volume = v }
        }
        RowLayout {
            spacing: 8
            IconButton { icon: "󰃠"; enabled: false; opacity: 1 }
            Slider { Layout.fillWidth: true; value: Sys.brightness; onMoved: v => Sys.setBrightness(v) }
        }

        Rectangle { Layout.fillWidth: true; Layout.topMargin: 2; implicitHeight: 1; color: Theme.border }

        RowLayout {
            Layout.preferredHeight: 34
            Label {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                text: root.page === "wifi" ? "Wi-Fi networks" : root.page === "bluetooth" ? "Bluetooth devices" : "Notifications"
                font.weight: Font.Bold
            }
            TextButton { visible: root.page !== ""; text: "Back"; onClicked: root.page = "" }
            TextButton { visible: root.page === "" && Notifs.list.length > 0; text: "Clear all"; onClicked: Notifs.clear() }
        }

        Loader {
            Layout.fillWidth: true
            visible: root.page !== ""
            active: visible
            sourceComponent: root.page === "wifi" ? wifiList : bluetoothList
            Component { id: wifiList; WifiList {} }
            Component { id: bluetoothList; BluetoothList { bar: root.bar } }
        }

        Label {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 10
            visible: root.page === "" && Notifs.list.length === 0
            text: "Nothing new"
            color: Theme.outline
        }
        Flickable {
            Layout.fillWidth: true
            visible: root.page === "" && Notifs.list.length > 0
            implicitHeight: Math.min(320, history.implicitHeight)
            contentHeight: history.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: history
                width: parent.width
                spacing: 8
                Repeater {
                    model: ScriptModel { values: Notifs.groups; objectProp: "app" }
                    Column {
                        id: group
                        required property var modelData
                        property bool expanded: false
                        width: history.width
                        spacing: 4

                        Item {
                            width: parent.width
                            height: 20
                            Label { anchors.left: parent.left; anchors.leftMargin: 4; anchors.verticalCenter: parent.verticalCenter; text: group.modelData.app; textFormat: Text.PlainText; font.pixelSize: 11; color: Theme.outline }
                            Label {
                                anchors.right: parent.right
                                anchors.rightMargin: 4
                                anchors.verticalCenter: parent.verticalCenter
                                visible: group.modelData.items.length > 1
                                text: group.expanded ? "show less" : "+" + (group.modelData.items.length - 1) + " more"
                                font.pixelSize: 11
                                color: Theme.primary
                                MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: group.expanded = !group.expanded }
                            }
                        }
                        Repeater {
                            model: ScriptModel { values: group.expanded ? group.modelData.items : group.modelData.items.slice(0, 1) }
                            NotifCard { required property var modelData; entry: modelData; width: group.width; showApp: false; now: clock.date }
                        }
                    }
                }
            }
        }
    }
}
