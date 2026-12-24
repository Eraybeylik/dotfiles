import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// New notifications, in a drawer in the top right corner of the monitor in use.
PanelWindow {
    id: win

    readonly property bool wanted: Notifs.popups.length > 0
    onWantedChanged: {
        if (wanted) {
            screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0];
            visible = true;
        }
    }

    visible: false
    anchors { top: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 460
    implicitHeight: 800
    color: "transparent"
    mask: Region { item: drawer }

    WlrLayershell.namespace: "quickshell:notifications"
    WlrLayershell.layer: WlrLayer.Overlay

    Drawer {
        id: drawer
        readonly property int inset: Sys.inset(win.screen)
        anchors { top: parent.top; right: parent.right; margins: inset }
        width: 400
        height: win.wanted ? Math.min(view.contentHeight + 20, win.height - 40) : 0
        corner: "top"
        Behavior on height {
            NumberAnimation {
                duration: win.wanted ? Theme.move : Theme.glide
                easing.type: Easing.BezierSpline
                easing.bezierCurve: win.wanted ? Theme.curveOpen : Theme.curveStandard
                onRunningChanged: if (!running && !win.wanted) win.visible = false
            }
        }
    }

    ListView {
        id: view
        x: drawer.x + 10
        y: drawer.y
        width: 380
        height: drawer.height
        topMargin: 10
        clip: true
        spacing: 8
        interactive: false
        model: ScriptModel { values: Notifs.popups }

        delegate: NotifCard {
            required property var modelData
            entry: modelData
            width: view.width
        }

        add: Transition { Move { property: "x"; from: 400; to: 0 } }
        remove: Transition { Glide { property: "x"; to: 400; duration: Theme.glideFast; easing.bezierCurve: Theme.curveClose } }
        displaced: Transition { Glide { property: "y" } }
    }
}
