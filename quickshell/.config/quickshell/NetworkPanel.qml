import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Wayland
import Quickshell.Widgets
import qs.network

// Network window in the look of the menu, takes the place of nmtui.
// Toggle: qs ipc call network toggle <wifi|saved|device>
Scope {
    id: root

    property bool mounted: false // stays true until the closing animation ends

    Connections {
        target: Nets
        function onOpenChanged(): void { if (Nets.open) root.mounted = true; }
    }
    IpcHandler {
        target: "network"
        function toggle(page: string): string {
            if (!Nets.pages.some(p => p.id === page))
                return "unknown page: " + page;
            Nets.open && Nets.page === page ? Nets.open = false : Nets.show(page);
            return "";
        }
    }
    FileView { id: wallpaper; path: MenuItems.home + "/.cache/last_wallpaper"; watchChanges: true; onFileChanged: reload(); printErrors: false }

    LazyLoader {
        active: root.mounted

        PanelWindow {
            id: win

            property real reveal: 0
            readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi)?.networks.values.find(n => n.connected) ?? null
            readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired && d.connected) ?? null
            readonly property bool online: wifi !== null || wired !== null
            readonly property var link: Sys.interfaces.find(i => wired ? i.name === wired.name : /^wl/.test(i.name)) ?? null

            function turn(step: int): void {
                const n = Nets.pages.length;
                Nets.page = Nets.pages[(Nets.pages.findIndex(p => p.id === Nets.page) + step + n) % n].id;
            }

            screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "quickshell:network"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: Nets.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            Component.onCompleted: reveal = 1
            Connections {
                target: Nets
                function onOpenChanged(): void { win.reveal = Nets.open ? 1 : 0; }
            }
            Behavior on reveal {
                NumberAnimation {
                    duration: Nets.open ? Theme.move : Theme.fadeFast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Nets.open ? Theme.curveOpen : Theme.curveStandard
                    onRunningChanged: if (!running && !Nets.open) root.mounted = false
                }
            }

            Rectangle { anchors.fill: parent; color: "black"; opacity: 0.25 * Math.min(1, win.reveal) }
            MouseArea { anchors.fill: parent; onClicked: Nets.open = false }

            ClippingRectangle {
                id: panel
                anchors.horizontalCenter: parent.horizontalCenter
                y: Math.round(parent.height * 0.14) + 30 * (1 - win.reveal)
                width: 700
                height: hero.height + tabs.height + body.height + footer.height + 26
                radius: 22
                color: Theme.glass
                border.width: 1
                border.color: Theme.border
                opacity: Math.min(1, win.reveal * 1.2)
                scale: 0.93 + 0.07 * win.reveal
                transformOrigin: Item.Top

                MouseArea { anchors.fill: parent } // clicks beside the entries do not close

                // ---- wallpaper, the current connection and the penguin ----
                Item {
                    id: hero
                    width: parent.width
                    height: 150

                    Image {
                        anchors.fill: parent
                        source: wallpaper.text().trim() ? "file://" + MenuItems.home + "/.cache/wallpreview/" + encodeURIComponent(wallpaper.text().trim().split("/").pop()) + ".jpg" : ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                    Rectangle {
                        anchors.fill: parent
                        gradient: Gradient {
                            GradientStop { position: 0; color: Qt.alpha(Theme.surface, 0.1) }
                            GradientStop { position: 0.55; color: Qt.alpha(Theme.surface, 0.55) }
                            GradientStop { position: 1; color: Theme.surface }
                        }
                    }
                    RowLayout {
                        anchors { left: parent.left; right: penguin.left; bottom: parent.bottom; leftMargin: 22; rightMargin: 16; bottomMargin: 14 }
                        spacing: 16
                        Rectangle {
                            implicitWidth: 56
                            implicitHeight: 56
                            radius: 16
                            color: win.online ? Theme.primary : Theme.track
                            Behavior on color { ColorFade {} }
                            Label { anchors.centerIn: parent; text: win.wired ? "󰈀" : win.wifi ? "󰖩" : "󰖪"; font.pixelSize: 28; color: win.online ? Theme.onPrimary : Theme.text }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3
                            Label { Layout.fillWidth: true; text: win.wired ? "Wired" : win.wifi?.name ?? "Not connected"; textFormat: Text.PlainText; elide: Text.ElideRight; font.pixelSize: 20; font.weight: Font.Bold }
                            Label { visible: win.online; text: `${win.link?.ip ?? "no address yet"}   󰁅 ${Sys.bytes(Sys.down)}   󰁝 ${Sys.bytes(Sys.up)}`; font.pixelSize: 12; color: Theme.textDim }
                        }
                    }
                    // Sleeps without a connection, hops when there is one again
                    PixelArt {
                        id: penguin
                        property real hop: 0
                        readonly property bool online: win.online
                        onOnlineChanged: if (online) hopping.restart()
                        anchors { right: parent.right; rightMargin: 38 }
                        y: parent.height + 7 - height - hop
                        source: Qt.resolvedUrl("sprites/penguin.png")
                        cell: Qt.size(12, 12)
                        factor: 5
                        frame: hop > 1 ? 2 : online ? 0 : 3
                        SequentialAnimation {
                            id: hopping
                            loops: 3
                            NumberAnimation { target: penguin; property: "hop"; to: 14; duration: 120; easing.type: Easing.OutQuad }
                            NumberAnimation { target: penguin; property: "hop"; to: 0; duration: 160; easing.type: Easing.InQuad }
                        }
                    }
                }

                Tabs {
                    id: tabs
                    x: 16
                    y: hero.height + 6
                    width: parent.width - 32
                    pages: Nets.pages
                    current: Nets.page
                    onPicked: id => Nets.page = id
                }

                Loader {
                    id: body
                    x: 16
                    y: tabs.y + tabs.height + 10
                    width: parent.width - 32
                    height: item?.implicitHeight ?? 0
                    focus: true
                    clip: true
                    sourceComponent: ({ wifi: wifiPage, saved: savedPage, device: devicePage })[Nets.page]
                    onLoaded: { item.focus = true; appear.restart(); }
                    Behavior on height { Glide {} }
                    Fade { id: appear; target: body; property: "opacity"; from: 0; to: 1; duration: Theme.fadeSlow }

                    Keys.onPressed: event => {
                        event.accepted = true;
                        switch (event.key) {
                        case Qt.Key_Escape: if (!item.back()) Nets.open = false; break;
                        case Qt.Key_Tab: win.turn(1); break;
                        case Qt.Key_Backtab: win.turn(-1); break;
                        default: event.accepted = false;
                        }
                    }
                    Component { id: wifiPage; WifiPage {} }
                    Component { id: savedPage; SavedPage {} }
                    Component { id: devicePage; DevicePage {} }
                }

                Label {
                    id: footer
                    x: 22
                    y: body.y + body.height + 4
                    width: parent.width - 44
                    height: 30
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    font.pixelSize: 11
                    color: body.item?.notice ? Theme.error : Theme.outline
                    text: body.item?.notice || (body.item?.hint ?? "")
                }
            }
        }
    }
}
