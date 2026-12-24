import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland

// Volume and brightness on the right side of the screen, the microphone joins when it changes.
// Shown on every monitor after a change, or where the pointer rests on the right side;
// stays while the pointer is on it.
// Volume follows PipeWire itself, so any source shows it (keys, headset, apps).
// Brightness is sent by hypr/scripts/brightness.sh: qs ipc call osd brightness 45
Scope {
    id: root

    property bool open: false
    property bool mounted: false // stays true until the closing animation ends
    property bool held: false // in use, does not close by itself
    property bool mic: false
    property ShellScreen only: null // opened by the pointer on this screen
    readonly property var speaker: Pipewire.defaultAudioSink?.audio ?? null
    readonly property var microphone: Pipewire.defaultAudioSource?.audio ?? null

    onOpenChanged: if (open) mounted = true
    function show(): void {
        if (held)
            return;
        only = null;
        open = true;
        hideTimer.restart();
    }
    function peek(screen: ShellScreen): void {
        if (open)
            return;
        only = screen;
        mic = false;
        open = true;
        hideTimer.restart();
    }

    function hold(on: bool): void {
        held = on;
        on ? hideTimer.stop() : hideTimer.restart();
    }

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: if (!root.held) root.open = false
    }

    IpcHandler {
        target: "osd"
        function brightness(percent: int): void {
            Sys.brightness = percent / 100;
            root.show();
        }
    }

    component Watcher: Scope {
        id: watcher
        required property PwNode node
        property bool armed: false // ignore the values a new device reports while connecting
        signal changed

        onNodeChanged: {
            armed = false;
            settle.restart();
        }

        Timer {
            id: settle
            interval: 1000
            running: true
            onTriggered: watcher.armed = true
        }
        PwObjectTracker { objects: [watcher.node] }
        Connections {
            target: watcher.node?.audio ?? null
            function onVolumesChanged(): void { if (watcher.armed) watcher.changed(); }
            function onMutedChanged(): void { if (watcher.armed) watcher.changed(); }
        }
    }

    Watcher { node: Pipewire.defaultAudioSink; onChanged: root.show() }
    Watcher { node: Pipewire.defaultAudioSource; onChanged: { root.mic = true; root.show(); } }

    // Middle of the right side, below fullscreen windows
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: edge
            required property ShellScreen modelData
            screen: modelData
            anchors.right: true
            implicitWidth: 4
            implicitHeight: 260
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "quickshell:osd-edge"
            WlrLayershell.layer: WlrLayer.Top

            Rectangle {
                anchors.fill: parent
                radius: 2
                color: Theme.primary
                opacity: dwell.running ? 1 : 0
                Behavior on opacity { Fade { duration: Theme.fadeFast } }
            }
            MouseArea { anchors.fill: parent; hoverEnabled: true; onEntered: dwell.start(); onExited: dwell.stop() }
            // Long enough not to open while crossing to the next screen
            Timer { id: dwell; interval: 200; onTriggered: root.peek(edge.modelData) }
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            readonly property bool shown: root.open && (!root.only || root.only === modelData)

            screen: modelData
            visible: root.mounted
            anchors.right: true
            exclusionMode: ExclusionMode.Ignore
            implicitWidth: 240
            implicitHeight: 300
            color: "transparent"
            mask: Region { item: drawer }

            WlrLayershell.namespace: "quickshell:osd"
            WlrLayershell.layer: WlrLayer.Overlay

            Drawer {
                id: drawer
                property real reveal: win.shown ? 1 : 0
                Behavior on reveal {
                    NumberAnimation {
                        duration: win.shown ? Theme.move : Theme.glide
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: win.shown ? Theme.curveOpen : Theme.curveStandard
                        onRunningChanged: if (!running && !root.open) { root.mounted = false; root.mic = false; }
                    }
                }
                anchors { right: parent.right; rightMargin: Sys.inset(win.screen); verticalCenter: parent.verticalCenter }
                width: (levels.width + 28) * reveal
                height: levels.height + 28

                HoverHandler {
                    id: over
                    onHoveredChanged: root.hold(hovered || levels.pressed)
                }

                // Slides out with the left edge, cut off at the frame
                Item {
                    anchors.fill: parent
                    clip: true
                    Row {
                        id: levels
                        readonly property bool pressed: volume.pressed || light.pressed || micLevel.pressed
                        onPressedChanged: root.hold(over.hovered || pressed)
                        x: 14
                        y: 14
                        spacing: 10
                        LevelBar {
                            id: micLevel
                            visible: root.mic
                            value: root.microphone?.volume ?? 0
                            dim: root.microphone?.muted ?? true
                            icon: dim ? "󰍭" : "󰍬"
                            onMoved: v => root.microphone.volume = v
                            onToggled: root.microphone.muted = !root.microphone.muted
                        }
                        LevelBar {
                            id: volume
                            value: root.speaker?.volume ?? 0
                            dim: root.speaker?.muted ?? true
                            icon: dim ? "󰝟" : value < 0.34 ? "󰕿" : value < 0.67 ? "󰖀" : "󰕾"
                            onMoved: v => root.speaker.volume = v
                            onToggled: root.speaker.muted = !root.speaker.muted
                        }
                        LevelBar {
                            id: light
                            value: Sys.brightness
                            icon: value < 0.34 ? "󰃞" : value < 0.67 ? "󰃟" : "󰃠"
                            onMoved: v => Sys.setBrightness(v)
                        }
                    }
                }
            }
        }
    }
}
