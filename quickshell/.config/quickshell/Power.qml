import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets

// Power menu: slanted cards that together show the wallpaper.
// Toggle: qs ipc call power toggle <entry selected first>
Scope {
    id: root

    property bool open: false
    property bool mounted: false
    property int index: 0

    function run(i: int): void {
        open = false;
        MenuItems.power[i].run();
    }

    IpcHandler {
        target: "power"
        function toggle(first: string): void {
            if (root.open) {
                root.open = false;
                return;
            }
            root.index = Math.max(0, MenuItems.power.findIndex(p => p.key === first));
            wallpaper.reload();
            root.mounted = true;
            root.open = true;
        }
    }
    FileView { id: wallpaper; path: MenuItems.home + "/.cache/last_wallpaper"; blockLoading: true; printErrors: false }

    LazyLoader {
        active: root.mounted

        PanelWindow {
            id: win

            property real reveal: 0
            readonly property int count: MenuItems.power.length
            readonly property int wide: 300
            readonly property int narrow: 128
            readonly property int gap: 10
            readonly property int tall: 380
            readonly property real slant: 0.32
            readonly property int total: wide + (count - 1) * (narrow + gap)

            screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "quickshell:power"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            Component.onCompleted: reveal = 1
            Connections {
                target: root
                function onOpenChanged(): void { win.reveal = root.open ? 1 : 0; }
            }
            Behavior on reveal {
                NumberAnimation {
                    duration: root.open ? 480 : 200
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curveStandard
                    onRunningChanged: if (!running && !root.open) root.mounted = false
                }
            }

            Rectangle { anchors.fill: parent; color: Qt.alpha(Theme.surface, 0.62); opacity: win.reveal }
            MouseArea { anchors.fill: parent; onClicked: root.open = false }

            Item {
                id: strip
                anchors.centerIn: parent
                width: win.total
                height: win.tall
                focus: true
                Keys.onPressed: event => {
                    event.accepted = true;
                    const letter = MenuItems.power.findIndex(p => p.letter === event.text.toUpperCase());
                    if (event.key === Qt.Key_Escape) root.open = false;
                    else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab) root.index = (root.index + win.count - 1) % win.count;
                    else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) root.index = (root.index + 1) % win.count;
                    else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.run(root.index);
                    else if (letter >= 0 && !event.isAutoRepeat && !(event.modifiers & ~Qt.ShiftModifier)) root.run(letter);
                }

                Row {
                    spacing: win.gap
                    Repeater {
                        model: MenuItems.power
                        Item {
                            id: card
                            required property var modelData
                            required property int index
                            readonly property bool selected: index === root.index
                            // From the middle outwards
                            readonly property real rise: Math.max(0, Math.min(1, win.reveal * 1.6 - Math.abs(index - (win.count - 1) / 2) * 0.24))

                            width: selected ? win.wide : win.narrow
                            height: win.tall
                            opacity: rise
                            transform: [
                                Matrix4x4 { matrix: Qt.matrix4x4(1, -win.slant, 0, win.slant * win.tall / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) },
                                Translate { y: (card.index % 2 ? 70 : -70) * (1 - card.rise) }
                            ]
                            Behavior on width { NumberAnimation { duration: 340; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curveOpen } }

                            ClippingRectangle {
                                anchors.fill: parent
                                radius: 16
                                color: Theme.surface
                                border.width: card.selected ? 2 : 1
                                border.color: card.selected ? Theme.primary : Theme.border

                                // The card is a window onto one wallpaper behind all of them
                                Item {
                                    width: parent.width
                                    height: win.tall
                                    transform: Matrix4x4 { matrix: Qt.matrix4x4(1, win.slant, 0, -win.slant * win.tall / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                                    Image {
                                        x: -card.x - win.tall * win.slant / 2
                                        y: (win.tall - height) / 2
                                        width: win.total + win.tall * win.slant
                                        height: width * 9 / 16
                                        source: wallpaper.text().trim() ? "file://" + MenuItems.home + "/.cache/wallpreview/" + encodeURIComponent(wallpaper.text().trim().split("/").pop()) + ".jpg" : ""
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                    }
                                }
                                Rectangle {
                                    anchors.fill: parent
                                    color: Theme.surface
                                    opacity: card.selected ? 0.45 : 0.74
                                    Behavior on opacity { NumberAnimation { duration: 220 } }
                                }
                            }

                            // Upright content
                            Item {
                                anchors.fill: parent
                                transform: Matrix4x4 { matrix: Qt.matrix4x4(1, win.slant, 0, -win.slant * win.tall / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 84
                                    height: 84
                                    radius: 26
                                    color: card.selected ? Theme.primary : "transparent"
                                    scale: card.selected ? 1 : 0.82
                                    Behavior on color { ColorAnimation { duration: 200 } }
                                    Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
                                    Label { anchors.centerIn: parent; text: card.modelData.glyph; font.pixelSize: 42; color: card.selected ? Theme.onPrimary : Theme.text }
                                }
                            }
                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: win.tall - 62
                                text: card.modelData.name
                                font.pixelSize: card.selected ? 18 : 12
                                font.weight: Font.Bold
                                color: card.selected ? Theme.text : Theme.textDim
                                transform: Matrix4x4 { matrix: Qt.matrix4x4(1, win.slant, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                            }
                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 22
                                text: card.modelData.letter
                                font.pixelSize: 12
                                color: card.selected ? Theme.primary : Theme.outline
                                transform: Matrix4x4 { matrix: Qt.matrix4x4(1, win.slant, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onPositionChanged: root.index = card.index
                                onClicked: root.run(card.index)
                            }
                        }
                    }
                }
            }
        }
    }
}
