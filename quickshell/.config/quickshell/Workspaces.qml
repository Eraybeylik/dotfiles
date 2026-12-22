import QtQuick
import Quickshell
import Quickshell.Hyprland

// Workspaces of this monitor; the underline slides to the active one.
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
        model: root.list
        Item {
            id: entry
            required property HyprlandWorkspace modelData
            required property int index
            x: index * root.cell
            width: root.cell
            height: 36

            Rectangle {
                anchors.fill: parent
                anchors.margins: 5
                anchors.leftMargin: 2
                anchors.rightMargin: 2
                radius: 8
                color: hover.containsMouse ? Theme.hover : "transparent"
            }
            Label {
                anchors.centerIn: parent
                text: entry.modelData.id
                color: entry.modelData.urgent ? Theme.error : entry.index === root.activeIndex ? Theme.primary : Theme.outline
                Behavior on color { ColorAnimation { duration: 200 } }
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

    // Leading edge moves faster than the trailing one, so the line stretches on the way
    Rectangle {
        property real from: root.activeIndex * root.cell + 7
        property real to: from + root.cell - 14
        visible: root.activeIndex >= 0
        x: Math.min(a, b)
        width: Math.abs(b - a)
        y: 32
        height: 2
        radius: 1
        color: Theme.primary
        property real a: from
        property real b: to
        Behavior on a { NumberAnimation { duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curveStandard } }
        Behavior on b { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curveStandard } }
    }
}
