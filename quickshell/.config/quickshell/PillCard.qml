import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// A card that grows out of an island of the bar on the monitor in use, above fullscreen windows.
PanelWindow {
    id: win

    required property var bar
    required property string pill
    property bool wanted: false
    property real fullWidth: 400
    property real fullHeight: 100
    default property alias content: body.data

    readonly property Pill origin: bar.pillOn(screen, pill)
    readonly property bool right: origin?.side === "right"

    onWantedChanged: {
        if (wanted) {
            if (!visible)
                screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0];
            visible = true;
        }
    }
    // The island is not there twice
    Binding { target: win.origin; property: "lent"; value: true; when: win.visible && !(win.origin?.grown ?? false) }

    visible: false
    anchors { top: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    implicitHeight: 800
    color: "transparent"
    mask: Region { item: card }

    WlrLayershell.namespace: "quickshell:card"
    WlrLayershell.layer: WlrLayer.Overlay

    Rectangle {
        id: card
        x: win.right ? (win.origin?.anchor ?? parent.width) - width : (parent.width - width) / 2
        y: Theme.barMargin
        width: win.wanted ? win.fullWidth : win.origin?.restWidth ?? 60
        height: win.wanted ? win.fullHeight : Theme.barHeight
        radius: Theme.barHeight / 2
        color: Theme.glass
        border { width: 1; color: Theme.border }
        clip: true
        Behavior on width { Resize { grown: win.wanted } }
        Behavior on height {
            Resize {
                grown: win.wanted
                onRunningChanged: if (!running && !win.wanted) win.visible = false
            }
        }
        Item {
            id: body
            x: win.right ? parent.width - width : (parent.width - width) / 2
            width: win.fullWidth
            height: parent.height
            opacity: win.wanted ? 1 : 0
            Behavior on opacity { Fade {} }
        }
    }
}
