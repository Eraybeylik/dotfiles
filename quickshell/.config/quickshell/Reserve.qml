import Quickshell
import Quickshell.Wayland

// Keeps windows off one side of the screen; draws nothing.
PanelWindow {
    id: root

    required property string side // left, right, top, bottom
    property int size: Theme.frame

    anchors {
        left: root.side !== "right"
        right: root.side !== "left"
        top: root.side !== "bottom"
        bottom: root.side !== "top"
    }
    implicitWidth: 1
    implicitHeight: 1
    exclusiveZone: size
    color: "transparent"
    mask: Region {}
    WlrLayershell.namespace: "quickshell:reserve"
}
