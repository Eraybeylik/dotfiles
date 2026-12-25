import Quickshell
import Quickshell.Wayland

// Keeps windows off the top of the screen; draws nothing.
PanelWindow {
    required property int size

    anchors { top: true; left: true; right: true }
    implicitHeight: 1
    exclusiveZone: size
    color: "transparent"
    mask: Region {}
    WlrLayershell.namespace: "quickshell:reserve"
}
