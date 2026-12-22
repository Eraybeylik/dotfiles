import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// New notifications, top right on the monitor in use.
PanelWindow {
    id: win

    readonly property bool wanted: Notifs.popups.length > 0
    onWantedChanged: {
        if (wanted) {
            screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0];
            leaving.stop();
            visible = true;
        } else {
            leaving.restart();
        }
    }
    Timer { id: leaving; interval: 350; onTriggered: win.visible = false }

    visible: false
    anchors { top: true; right: true }
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    implicitWidth: 400
    implicitHeight: 760
    color: "transparent"
    mask: Region { item: area }

    WlrLayershell.namespace: "quickshell:notifications"
    WlrLayershell.layer: WlrLayer.Overlay

    Item {
        id: area
        x: 10
        y: 8
        width: 380
        height: Math.min(view.contentHeight, view.height)
    }

    ListView {
        id: view
        x: 10
        y: 8
        width: 380
        height: parent.height - 16
        spacing: 8
        interactive: false
        model: ScriptModel { values: Notifs.popups }

        delegate: NotifCard {
            required property var modelData
            entry: modelData
            width: view.width
            solid: true
        }

        add: Transition { NumberAnimation { property: "x"; from: 400; to: 0; duration: 420; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curveOpen } }
        remove: Transition { NumberAnimation { property: "x"; to: 400; duration: 220; easing.type: Easing.InCubic } }
        displaced: Transition { NumberAnimation { property: "y"; duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curveStandard } }
    }
}
