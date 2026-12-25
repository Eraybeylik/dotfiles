import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets

// Workspaces of this monitor with the apps on them; the filled pill slides to the active one,
// a pale one follows the pointer.
Item {
    id: root

    required property ShellScreen screen
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property var list: Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor === monitor)
    readonly property int activeIndex: list.findIndex(w => w === monitor?.activeWorkspace)
    readonly property Item activeCell: cells.count > activeIndex && activeIndex >= 0 ? cells.itemAt(activeIndex) : null
    readonly property int maxIcons: 3
    property Item hovered: null

    // One icon per app, in the order the windows were opened
    function icons(workspace: HyprlandWorkspace): var {
        const apps = workspace.toplevels.values.map(t => t.wayland?.appId || t.lastIpcObject.class || "").filter(a => a);
        return [...new Set(apps)].map(a => Quickshell.iconPath(DesktopEntries.heuristicLookup(a)?.icon ?? a, "application-x-executable"));
    }

    implicitWidth: row.width
    implicitHeight: Theme.barHeight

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

    // Leading edge moves faster than the trailing one, so the pill stretches on the way
    component Marker: Rectangle {
        property Item cell: null
        property real a: cell?.x ?? 0
        property real b: (cell?.x ?? 0) + (cell?.width ?? 0)
        x: Math.min(a, b)
        y: 4
        width: Math.abs(b - a)
        height: 26
        radius: 13
        Behavior on a { Glide {} }
        Behavior on b { Glide { duration: Theme.glideFast } }
    }
    Marker { cell: root.activeCell; visible: cell !== null; color: Theme.primary }
    Marker {
        id: pale
        property bool on: root.hovered !== null && root.hovered !== root.activeCell
        opacity: on ? 1 : 0
        color: Theme.track
        Behavior on opacity { Fade { duration: Theme.fadeFast } }
        // Stays where it was while it fades
        Connections { target: root; function onHoveredChanged(): void { if (root.hovered) pale.cell = root.hovered; } }
    }

    Row {
        id: row
        y: 4
        Repeater {
            id: cells
            model: root.list
            Item {
                id: cell
                required property HyprlandWorkspace modelData
                required property int index
                readonly property bool current: index === root.activeIndex
                readonly property var apps: root.icons(modelData)
                width: Math.max(26, content.width + 18)
                height: 26

                Ripple { area: mouse; radius: 13 }
                Row {
                    id: content
                    anchors.centerIn: parent
                    spacing: 5
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: cell.modelData.id
                        font.weight: cell.current ? Font.Bold : Font.Medium
                        color: cell.current ? Theme.onPrimary : cell.modelData.urgent ? Theme.error : cell.apps.length ? Theme.text : Theme.outline
                        Behavior on color { ColorFade {} }
                    }
                    Repeater {
                        model: cell.apps.slice(0, root.maxIcons)
                        IconImage {
                            required property string modelData
                            anchors.verticalCenter: parent.verticalCenter
                            implicitSize: 16
                            source: modelData
                        }
                    }
                    Label {
                        visible: cell.apps.length > root.maxIcons
                        anchors.verticalCenter: parent.verticalCenter
                        text: "+" + (cell.apps.length - root.maxIcons)
                        font.pixelSize: 10
                        color: cell.current ? Theme.onPrimary : Theme.textDim
                    }
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: root.hovered = cell
                    onExited: if (root.hovered === cell) root.hovered = null
                    onClicked: cell.modelData.activate()
                }
            }
        }
    }
}
