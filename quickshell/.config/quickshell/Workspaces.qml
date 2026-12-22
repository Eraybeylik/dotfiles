import QtQuick
import Quickshell
import Quickshell.Hyprland

// Workspaces of this monitor. The penguin stands on the active one and walks to the
// next; the others are fish, eaten on arrival. Hovering a fish shows its number.
// Idea: the pacman workspaces of ilyamiro/serpantinum; sprites are our own.
Item {
    id: root

    required property ShellScreen screen
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property var list: Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor === monitor)
    readonly property int activeIndex: list.findIndex(w => w === monitor?.activeWorkspace)
    readonly property int cell: 32

    implicitWidth: list.length * cell
    implicitHeight: 36

    WheelHandler {
        property real turned: 0
        onWheel: event => {
            turned += event.angleDelta.y;
            if (Math.abs(turned) < 120)
                return;
            Hyprland.dispatch(`hl.dsp.focus({ workspace = "${turned > 0 ? "m-1" : "m+1"}" })`);
            turned = 0;
        }
    }

    Repeater {
        model: ScriptModel { values: root.list } // keeps entries, so they can move and shrink

        Item {
            id: entry
            required property HyprlandWorkspace modelData
            required property int index
            readonly property bool eaten: Math.abs(penguin.x + penguin.width / 2 - x - width / 2) < 16

            x: index * root.cell
            width: root.cell
            height: 36
            Behavior on x { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 5
                anchors.leftMargin: 2
                anchors.rightMargin: 2
                radius: 8
                color: hover.containsMouse ? Theme.hover : "transparent"
            }
            PixelArt {
                anchors.centerIn: parent
                source: "sprites/fish.png"
                cell: Qt.size(10, 5)
                frame: entry.modelData.urgent ? 1 : 0
                scale: entry.eaten ? 0 : 1
                opacity: hover.containsMouse ? 0 : 1
                Behavior on scale { NumberAnimation { duration: entry.eaten ? 90 : 260; easing.type: Easing.OutBack } }
                Behavior on opacity { NumberAnimation { duration: 120 } }
            }
            Label {
                anchors.centerIn: parent
                visible: !entry.eaten
                opacity: hover.containsMouse ? 1 : 0
                text: entry.modelData.id
                color: entry.modelData.urgent ? Theme.error : Theme.text
                Behavior on opacity { NumberAnimation { duration: 120 } }
            }
            MouseArea {
                id: hover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: entry.modelData.activate()
            }
        }
    }

    PixelArt {
        id: penguin

        readonly property real goal: root.activeIndex * root.cell + (root.cell - width) / 2
        property bool ready: false
        property bool facingLeft: false
        property int stride: 0
        property bool blink: false

        function go(): void {
            if (root.activeIndex < 0 || goal === x && !walk.running)
                return;
            walk.stop();
            if (!ready) { // first position after start: no walk
                x = goal;
                ready = true;
                return;
            }
            facingLeft = goal < x;
            walk.to = goal;
            walk.duration = Math.min(700, 180 + Math.abs(goal - x) * 6);
            walk.start();
        }
        onGoalChanged: go()
        Component.onCompleted: go()

        visible: root.activeIndex >= 0
        source: "sprites/penguin.png"
        cell: Qt.size(12, 12)
        frame: walk.running ? 1 + stride % 2 : blink ? 3 : 0
        mirror: facingLeft
        y: 6 - (walk.running && stride % 2 ? 2 : 0)

        NumberAnimation { id: walk; target: penguin; property: "x"; easing.type: Easing.InOutSine }
        Timer { interval: 85; repeat: true; running: walk.running; onTriggered: penguin.stride++ }
        Timer {
            interval: penguin.blink ? 140 : 3000 + Math.random() * 4000
            running: true
            repeat: true
            onTriggered: penguin.blink = !penguin.blink
        }
    }
}
