import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets

// Workspaces of this monitor with the apps on them; the filled pill slides to the active one.
Rectangle {
    id: root

    required property ShellScreen screen
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property var list: Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor === monitor)
    readonly property int activeIndex: list.findIndex(w => w === monitor?.activeWorkspace)
    readonly property Item activeCell: cells.count > activeIndex && activeIndex >= 0 ? cells.itemAt(activeIndex) : null
    readonly property int maxIcons: 3

    // One icon per app, in the order the windows were opened
    function icons(workspace: HyprlandWorkspace): var {
        const apps = workspace.toplevels.values.map(t => t.wayland?.appId || t.lastIpcObject.class || "").filter(a => a);
        return [...new Set(apps)].map(a => Quickshell.iconPath(DesktopEntries.heuristicLookup(a)?.icon ?? a, "application-x-executable"));
    }

    implicitWidth: 36
    implicitHeight: column.height + 6
    radius: 13
    color: Theme.card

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
    Rectangle {
        property real a: root.activeCell?.y ?? 0
        property real b: (root.activeCell?.y ?? 0) + (root.activeCell?.height ?? 0)
        visible: root.activeCell !== null
        x: 3
        y: 3 + Math.min(a, b)
        width: 30
        height: Math.abs(b - a)
        radius: 10
        color: Theme.primary
        Behavior on a { Glide {} }
        Behavior on b { Glide { duration: Theme.glideFast } }
    }

    Column {
        id: column
        x: 3
        y: 3
        Repeater {
            id: cells
            model: root.list
            Item {
                id: cell
                required property HyprlandWorkspace modelData
                required property int index
                readonly property bool current: index === root.activeIndex
                readonly property var apps: root.icons(modelData)
                width: 30
                height: 28 + content.height

                Rectangle {
                    anchors.fill: parent
                    radius: 10
                    color: hover.containsMouse && !cell.current ? Theme.hover : "transparent"
                    Ripple { area: hover }
                }
                Label {
                    width: parent.width
                    height: 28
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: cell.modelData.id
                    font.weight: cell.current ? Font.Bold : Font.Medium
                    color: cell.current ? Theme.onPrimary : cell.modelData.urgent ? Theme.error : cell.apps.length ? Theme.text : Theme.outline
                    Behavior on color { ColorFade {} }
                }
                Column {
                    id: content
                    y: 26
                    width: parent.width
                    spacing: 4
                    bottomPadding: cell.apps.length ? 4 : 0
                    Repeater {
                        model: cell.apps.slice(0, root.maxIcons)
                        IconImage {
                            required property string modelData
                            anchors.horizontalCenter: parent.horizontalCenter
                            implicitSize: 16
                            source: modelData
                        }
                    }
                    Label {
                        visible: cell.apps.length > root.maxIcons
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "+" + (cell.apps.length - root.maxIcons)
                        font.pixelSize: 10
                        color: cell.current ? Theme.onPrimary : Theme.textDim
                    }
                }
                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: cell.modelData.activate()
                }
            }
        }
    }
}
