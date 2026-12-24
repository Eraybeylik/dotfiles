import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Toasts, in a drawer in the bottom right corner of the monitor in use.
PanelWindow {
    id: win

    readonly property bool wanted: Toasts.list.length > 0
    onWantedChanged: {
        if (wanted) {
            screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0];
            visible = true;
        }
    }

    visible: false
    anchors { bottom: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 380
    implicitHeight: 320
    color: "transparent"
    mask: Region {} // only to look at

    WlrLayershell.namespace: "quickshell:toasts"
    WlrLayershell.layer: WlrLayer.Overlay

    Drawer {
        id: drawer
        anchors { bottom: parent.bottom; right: parent.right; margins: Sys.inset(win.screen) }
        width: 310
        height: win.wanted ? view.contentHeight + 16 : 0
        corner: "bottom"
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
        x: drawer.x + 8
        y: drawer.y
        width: drawer.width - 16
        height: drawer.height
        topMargin: 8
        clip: true
        interactive: false
        model: ScriptModel { values: Toasts.list; objectProp: "key" }

        delegate: Item {
            id: toast
            required property var modelData
            width: view.width
            height: 52

            Rectangle {
                id: face
                x: 6
                anchors.verticalCenter: parent.verticalCenter
                width: 36
                height: 36
                radius: 11
                color: Qt.alpha(Theme.primary, 0.18)
                Label { anchors.centerIn: parent; text: toast.modelData.icon; font.pixelSize: 19; color: Theme.primary }
            }
            Column {
                anchors { left: face.right; leftMargin: 12; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                spacing: 1
                Label { width: parent.width; text: toast.modelData.title; textFormat: Text.PlainText; elide: Text.ElideRight; font.weight: Font.Bold }
                Label { width: parent.width; visible: text; text: toast.modelData.text; textFormat: Text.PlainText; elide: Text.ElideRight; maximumLineCount: 1; font.pixelSize: 11; color: Theme.textDim }
            }
        }

        add: Transition { Move { property: "x"; from: 310; to: 0 } }
        remove: Transition { Glide { property: "x"; to: 310; duration: Theme.glideFast; easing.bezierCurve: Theme.curveClose } }
        displaced: Transition { Glide { property: "y" } }
    }
}
