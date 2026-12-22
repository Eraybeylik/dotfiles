import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland

// Volume, microphone and brightness popup on every monitor.
// Volume follows PipeWire itself, so any source shows it (keys, headset, apps).
// Brightness is sent by waybar/scripts/brightness.sh: qs ipc call osd brightness 45
Scope {
    id: root

    property bool open: false
    property bool mounted: false // stays true until the closing animation ends
    property string icon: ""
    property real value: 0
    property bool off: false

    function show(icon: string, value: real, off: bool): void {
        root.icon = icon;
        root.value = Math.max(0, Math.min(1, value));
        root.off = off;
        mounted = true;
        open = true;
        hideTimer.restart();
    }

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: root.open = false
    }
    Timer {
        interval: 300
        running: !root.open && root.mounted
        onTriggered: root.mounted = false
    }

    IpcHandler {
        target: "osd"
        function brightness(percent: int): void {
            Sys.brightness = percent / 100;
            root.show(percent < 34 ? "󰃞" : percent < 67 ? "󰃟" : "󰃠", percent / 100, false);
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

    Watcher {
        node: Pipewire.defaultAudioSink
        onChanged: {
            const a = node.audio, v = a.volume;
            root.show(a.muted ? "󰝟" : v < 0.34 ? "󰕿" : v < 0.67 ? "󰖀" : "󰕾", v, a.muted);
        }
    }
    Watcher {
        node: Pipewire.defaultAudioSource
        onChanged: root.show(node.audio.muted ? "󰍭" : "󰍬", node.audio.volume, node.audio.muted)
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData

            screen: modelData
            visible: root.mounted
            anchors.bottom: true
            margins.bottom: 60
            exclusionMode: ExclusionMode.Ignore
            implicitWidth: 340
            implicitHeight: 100
            color: "transparent"
            mask: Region {} // clicks go through

            WlrLayershell.namespace: "quickshell:osd"
            WlrLayershell.layer: WlrLayer.Overlay

            Rectangle {
                id: pill

                property real reveal: root.open ? 1 : 0
                Behavior on reveal {
                    NumberAnimation { duration: root.open ? 350 : 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curveOpen }
                }

                anchors.horizontalCenter: parent.horizontalCenter
                y: 24 + 30 * (1 - reveal)
                width: 300
                height: 52
                scale: 0.85 + 0.15 * reveal
                opacity: Math.max(0, Math.min(1, reveal))
                radius: 16
                color: Theme.glass
                border.color: Theme.border
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 18
                    anchors.rightMargin: 18
                    spacing: 14

                    Label {
                        Layout.preferredWidth: 22
                        text: root.icon
                        font.pixelSize: 20
                        color: root.off ? Theme.outline : Theme.primary
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 8
                        radius: 4
                        color: Theme.track

                        Rectangle {
                            width: Math.max(root.value > 0 ? height : 0, parent.width * root.value)
                            height: parent.height
                            radius: 4
                            color: root.off ? Theme.outline : Theme.primary
                            Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curveStandard } }
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                    }
                    Label {
                        Layout.preferredWidth: 34
                        horizontalAlignment: Text.AlignRight
                        text: root.off ? "off" : Math.round(root.value * 100) + "%"
                        color: root.off ? Theme.outline : Theme.text
                    }
                }
            }
        }
    }
}
