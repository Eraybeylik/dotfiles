import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import qs

// Quick settings and notification history.
Item {
    id: root
    required property var bar
    property string page: "" // "", wifi, bluetooth, caffeine
    property bool clearing: false // the cards leave one after another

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
    Component.onCompleted: {
        Notifs.panelOpen = true;
        Sys.refreshToggles();
    }
    Component.onDestruction: {
        Notifs.panelOpen = false;
        if (clearing)
            Notifs.clear();
    }
    Timer {
        running: root.clearing
        interval: Math.min(8, Notifs.groups.length) * 50 + Theme.glide
        onTriggered: { Notifs.clear(); root.clearing = false; }
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    ColumnLayout {
        id: column
        x: 16
        y: 16
        width: parent.width - 32
        spacing: 10

        RowLayout {
            Layout.rightMargin: root.bar.host.restWidth - 6 // the bell stays in this corner
            Greeting { Layout.fillWidth: true }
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
                detail: Sys.caffeineTime
                active: Sys.caffeine
                expandable: true
                onExpanded: root.show("caffeine")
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
            QuickTile {
                icon: "󰓅"
                label: "Performance"
                active: Sys.performance
                onToggled: Quickshell.execDetached([Sys.scripts + "/performance.sh", "toggle"])
            }
            QuickTile {
                icon: "󰂵"
                label: "E-book mode"
                active: Sys.ebook
                onToggled: Quickshell.execDetached([Sys.scripts + "/screen-filter.sh", "grayscale"])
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
                text: root.page === "wifi" ? "Wi-Fi networks" : root.page === "bluetooth" ? "Bluetooth devices" : root.page === "caffeine" ? "Keep the screen awake" : "Notifications"
                font.weight: Font.Bold
            }
            TextButton { visible: root.page !== ""; text: "Back"; onClicked: root.page = "" }
            TextButton { visible: root.page === "" && Notifs.list.length > 0; text: "Clear all"; onClicked: root.clearing = true }
        }

        Loader {
            Layout.fillWidth: true
            visible: root.page !== ""
            active: visible
            sourceComponent: ({ wifi: wifiList, bluetooth: bluetoothList, caffeine: caffeineTimes })[root.page]
            Component { id: wifiList; WifiList {} }
            Component { id: bluetoothList; BluetoothList { bar: root.bar } }
            Component {
                id: caffeineTimes
                RowLayout {
                    spacing: 6
                    Repeater {
                        model: [["1 hour", "60"], ["2 hours", "120"], ["No limit", ""]]
                        TextButton {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            text: modelData[0]
                            onClicked: { Quickshell.execDetached([Sys.scripts + "/caffeine.sh", "on", modelData[1]]); root.page = ""; }
                        }
                    }
                }
            }
        }

        SleepingPenguin {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 10
            visible: root.page === "" && Notifs.list.length === 0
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
                        required property int index
                        property bool expanded: false
                        width: history.width
                        spacing: 4
                        transform: Translate { id: slide }
                        SequentialAnimation {
                            running: root.clearing
                            PauseAnimation { duration: Math.max(0, Math.min(8, group.index)) * 50 }
                            Glide { target: slide; property: "x"; to: 400; easing.bezierCurve: Theme.curveClose }
                        }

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
