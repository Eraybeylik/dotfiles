import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets

// Wallpaper picker: a strip of slanted previews. Arrows, wheel or typing to find one,
// Enter or a click to apply. Look inspired by the picker of ilyamiro/serpantinum.
// Toggle: qs ipc call wallpapers toggle
Scope {
    id: root

    readonly property string folder: Quickshell.env("HOME") + "/Pictures/Wallpapers/"
    readonly property string previews: Quickshell.env("HOME") + "/.cache/wallpreview/"
    readonly property var swatches: ({ red: "#ef596f", orange: "#e8843c", yellow: "#e5c07b", green: "#57b96a", blue: "#4d9fff", purple: "#8b7cf6", pink: "#f07ab8", gray: "#868e9c" })

    property var all: [] // { name, color }
    property bool open: false
    property bool mounted: false // stays true until the closing animation ends

    function show(): void {
        list.running = true; // picks up new files
        last.reload();
        mounted = true;
        open = true;
    }
    function apply(name: string): void {
        open = false;
        Quickshell.execDetached(["sh", "-c", 'awww img "$1" --transition-fps 60 --transition-type wipe --transition-angle 30 --transition-duration 1.8; exec ~/.config/hypr/scripts/apply-wallpaper.sh "$1"', "sh", folder + name]);
    }

    IpcHandler {
        target: "wallpapers"
        function toggle(): void { root.open ? root.open = false : root.show(); }
        function random(): void {
            last.reload();
            const others = root.all.filter(w => root.folder + w.name !== last.text().trim());
            if (others.length)
                root.apply(others[Math.floor(Math.random() * others.length)].name);
        }
    }

    FileView { id: last; path: Quickshell.env("HOME") + "/.cache/last_wallpaper"; blockLoading: true; printErrors: false }
    Process {
        id: list
        running: true // previews are ready before the first use
        command: [Sys.scripts + "/wall-list.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                const fresh = text.trim().split("\n").filter(l => l).map(l => ({ name: l.split("\t")[0], color: l.split("\t")[1] }));
                if (JSON.stringify(fresh) !== JSON.stringify(root.all))
                    root.all = fresh;
            }
        }
    }

    LazyLoader {
        active: root.mounted

        PanelWindow {
            id: win

            property string group: ""
            property string search: ""
            readonly property var shown: root.all.filter(w => (!group || w.color === group) && w.name.toLowerCase().includes(search.toLowerCase()))
            property int index: 0
            property real position: index // fractional while moving; places every card
            property bool jump: true
            property real reveal: 0

            // Card geometry
            readonly property int wide: 660
            readonly property int narrow: 130
            readonly property int gap: 10
            readonly property int tall: 430
            readonly property real slant: 0.32

            function select(i: int): void {
                jump = false;
                index = Math.max(0, Math.min(shown.length - 1, i));
            }
            // After a filter change: stay on the same wallpaper if it is still listed
            function refilter(change: var): void {
                const name = shown[index]?.name;
                change();
                jump = true;
                index = Math.max(0, shown.findIndex(w => w.name === name));
                strip.opacity = 0;
                fade.restart();
            }

            screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "quickshell:wallpapers"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            Component.onCompleted: {
                const current = last.text().trim().split("/").pop();
                index = Math.max(0, shown.findIndex(w => w.name === current));
                reveal = 1;
            }
            Connections {
                target: root
                function onOpenChanged(): void { win.reveal = root.open ? 1 : 0; }
            }
            Behavior on position { enabled: !win.jump; SmoothedAnimation { duration: Theme.glide; velocity: -1 } }
            Behavior on reveal {
                NumberAnimation {
                    duration: root.open ? Theme.move : Theme.glideFast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curveStandard
                    onRunningChanged: if (!running && !root.open) root.mounted = false
                }
            }

            Item {
                anchors.fill: parent
                focus: true
                Keys.onPressed: event => {
                    event.accepted = true;
                    switch (event.key) {
                    case Qt.Key_Escape: win.search ? win.refilter(() => win.search = "") : root.open = false; break;
                    case Qt.Key_Left: case Qt.Key_Up: win.select(win.index - 1); break;
                    case Qt.Key_Right: case Qt.Key_Down: case Qt.Key_Tab: win.select(win.index + 1); break;
                    case Qt.Key_PageUp: win.select(win.index - 6); break;
                    case Qt.Key_PageDown: win.select(win.index + 6); break;
                    case Qt.Key_Home: win.select(0); break;
                    case Qt.Key_End: win.select(win.shown.length - 1); break;
                    case Qt.Key_Return: case Qt.Key_Enter: if (win.shown.length) root.apply(win.shown[win.index].name); break;
                    case Qt.Key_Backspace: win.refilter(() => win.search = win.search.slice(0, -1)); break;
                    default:
                        if (event.text >= " " && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)))
                            win.refilter(() => win.search += event.text);
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: Qt.alpha(Theme.surface, 0.62)
                    opacity: win.reveal
                }
                MouseArea {
                    property real turned: 0
                    anchors.fill: parent
                    onClicked: root.open = false
                    onWheel: event => {
                        turned += event.angleDelta.y || -event.angleDelta.x;
                        if (Math.abs(turned) < 120)
                            return;
                        win.select(win.index + (turned < 0 ? 1 : -1));
                        turned = 0;
                    }
                }

                // ---- filter bar ----
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height / 2 - win.tall / 2 - 96 - 40 * (1 - win.reveal)
                    width: filters.implicitWidth + 24
                    height: 52
                    radius: 16
                    color: Theme.glass
                    border.width: 1
                    border.color: Theme.border
                    opacity: win.reveal
                    MouseArea { anchors.fill: parent } // clicks beside the chips do not close

                    RowLayout {
                        id: filters
                        anchors.centerIn: parent
                        spacing: 6

                        TextButton { text: "All"; selected: !win.group; onClicked: win.refilter(() => win.group = "") }
                        Repeater {
                            model: Object.keys(root.swatches).filter(c => root.all.some(w => w.color === c))
                            Item {
                                id: chip
                                required property string modelData
                                readonly property bool chosen: win.group === modelData
                                implicitWidth: 32
                                implicitHeight: 34
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 24
                                    height: 24
                                    radius: 8
                                    color: root.swatches[chip.modelData]
                                    border.width: chip.chosen ? 2 : 0
                                    border.color: Theme.text
                                    scale: chip.chosen ? 1.2 : chipMouse.containsMouse ? 1.1 : 1
                                    Behavior on scale { Move { duration: Theme.moveFast } }
                                }
                                MouseArea { id: chipMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.refilter(() => win.group = chip.chosen ? "" : chip.modelData) }
                            }
                        }
                        IconButton { icon: "󰒝"; onClicked: win.select(Math.floor(Math.random() * win.shown.length)) }
                        Label {
                            Layout.leftMargin: 6
                            Layout.rightMargin: 6
                            text: win.search ? "󰍉  " + win.search : "󰍉  type to search"
                            color: win.search ? Theme.text : Theme.outline
                        }
                    }
                }

                // ---- strip ----
                Item {
                    id: strip
                    anchors.fill: parent
                    Fade { id: fade; target: strip; property: "opacity"; to: 1; duration: Theme.fadeSlow }

                    Repeater {
                        model: win.shown
                        Item {
                            id: card
                            required property var modelData
                            required property int index
                            readonly property real distance: index - win.position
                            readonly property real near: Math.max(0, 1 - Math.abs(distance)) // 1 in the center
                            readonly property bool inView: Math.abs(distance) < 9
                            readonly property real first: (win.wide + win.narrow) / 2 + win.gap
                            readonly property real offset: Math.abs(distance) <= 1 ? distance * first
                                : Math.sign(distance) * (first + (Math.abs(distance) - 1) * (win.narrow + win.gap))

                            visible: inView
                            width: win.narrow + (win.wide - win.narrow) * near
                            height: win.tall - 14 * Math.min(8, Math.abs(distance))
                            // Cards fly in from the sides, the outer ones from further away
                            x: strip.width / 2 - width / 2 + offset * (1 + 0.35 * (1 - win.reveal))
                            y: (strip.height - height) / 2 + 60 * (1 - win.reveal)
                            opacity: win.reveal * (1 - Math.max(0, Math.abs(distance) - 3) * 0.12)
                            transform: Matrix4x4 {
                                matrix: Qt.matrix4x4(1, -win.slant, 0, win.slant * card.height / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                            }

                            ClippingRectangle {
                                anchors.fill: parent
                                radius: 14
                                color: Theme.surface

                                // Sheared back, so the picture itself stays upright
                                Image {
                                    readonly property int full: win.wide + win.tall * win.slant
                                    x: (card.width - full) / 2
                                    y: (card.height - win.tall) / 2
                                    width: full
                                    height: win.tall
                                    source: card.inView ? "file://" + root.previews + card.modelData.name.split("/").map(encodeURIComponent).join("/") + ".jpg" : ""
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    transform: Matrix4x4 {
                                        matrix: Qt.matrix4x4(1, win.slant, 0, -win.slant * win.tall / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                                    }
                                }
                                Rectangle { anchors.fill: parent; color: Theme.surface; opacity: 0.35 * (1 - card.near) * (cardMouse.containsMouse ? 0.3 : 1) }
                            }
                            Rectangle {
                                anchors.fill: parent
                                radius: 14
                                color: "transparent"
                                antialiasing: true
                                border.width: 2
                                border.color: Theme.primary
                                opacity: card.near
                            }
                            MouseArea {
                                id: cardMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: card.index === win.index ? root.apply(card.modelData.name) : win.select(card.index)
                            }
                        }
                    }
                }

                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height / 2 + win.tall / 2 + 32
                    spacing: 6
                    opacity: win.reveal
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: win.shown[win.index]?.name.replace(/\.[^.]+$/, "") ?? (list.running ? "Preparing previews..." : "No match")
                        textFormat: Text.PlainText
                        font.pixelSize: 15
                        font.weight: Font.Bold
                    }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: win.shown.length ? `${win.index + 1} / ${win.shown.length}` : ""
                        color: Theme.textDim
                    }
                }
            }
        }
    }
}
