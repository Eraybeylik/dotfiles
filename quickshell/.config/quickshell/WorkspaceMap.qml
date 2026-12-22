import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets

// Every workspace as a small screen with its windows in place.
// Drag a window to another workspace, click one to go there.
// Idea from quickshell-overview and pocket-dots, see THIRD_PARTY.md.
Item {
    id: root

    required property var items // windows that match the search, last used first
    required property int index
    required property string screenName // the monitor the menu is on
    property real wave: 1
    signal hovered(index: int)
    signal chosen(item: var)

    readonly property int columns: 6
    readonly property int gap: 12
    readonly property real cellWidth: (width - (columns - 1) * gap) / columns
    readonly property real cellHeight: cellWidth * 9 / 16
    // 1-5 and 6-10, the scratchpad on its own at the right
    readonly property var places: [
        ...Array.from({ length: 10 }, (_, i) => ({ name: String(i + 1), x: (i % 5) * (cellWidth + gap), y: Math.floor(i / 5) * (cellHeight + gap) })),
        { name: "special:magic", x: 5 * (cellWidth + gap), y: (cellHeight + gap) / 2 }
    ]

    implicitHeight: 2 * cellHeight + gap + 8

    function placeAt(x: real, y: real): var {
        return places.find(p => x >= p.x && x <= p.x + cellWidth && y >= p.y && y <= p.y + cellHeight) ?? null;
    }
    // Workspace, size and position of a window inside the map
    function frame(toplevel: var, name: string): var {
        const ipc = toplevel?.lastIpcObject;
        const place = places.find(p => p.name === name);
        const m = toplevel?.monitor;
        if (!ipc?.at || !place || !m)
            return { x: 0, y: 0, width: 0, height: 0 };
        const sx = cellWidth / (m.width / m.scale), sy = cellHeight / (m.height / m.scale);
        const width = Math.min(cellWidth - 6, ipc.size[0] * sx), height = Math.min(cellHeight - 6, ipc.size[1] * sy);
        return {
            x: place.x + Math.max(3, Math.min(cellWidth - width - 3, (ipc.at[0] - m.x) * sx)),
            y: place.y + Math.max(3, Math.min(cellHeight - height - 3, (ipc.at[1] - m.y) * sy)),
            width, height
        };
    }
    // The closest window in that direction
    function neighbor(from: int, dx: int, dy: int): int {
        const center = item => {
            const f = frame(item.toplevel, item.toplevel?.workspace?.name ?? "");
            return [f.x + f.width / 2, f.y + f.height / 2];
        };
        if (!items[from])
            return from;
        const [x, y] = center(items[from]);
        let best = from, least = Infinity;
        items.forEach((item, i) => {
            const [a, b] = center(item);
            const ahead = (a - x) * dx + (b - y) * dy, aside = Math.abs((a - x) * dy) + Math.abs((b - y) * dx);
            if (ahead > 4 && ahead + 2 * aside < least) {
                least = ahead + 2 * aside;
                best = i;
            }
        });
        return best;
    }
    function move(toplevel: var, name: string): void {
        Hyprland.dispatch(`hl.dsp.window.move({ window = "address:0x${toplevel.address}", workspace = "${name}", follow = false })`);
        settle.restart();
        moving.restart();
    }
    // Hyprland reports the new positions only when asked
    Timer { id: moving; interval: 1500 }
    Timer { id: settle; interval: 120; onTriggered: Hyprland.refreshToplevels() }

    // ---- workspaces ----
    Repeater {
        model: root.places
        Rectangle {
            id: cell
            required property var modelData
            required property int index
            readonly property bool special: index === 10
            readonly property HyprlandMonitor shownOn: Hyprland.monitors.values.find(m => special ? m.lastIpcObject?.specialWorkspace?.name === modelData.name : m.activeWorkspace?.name === modelData.name) ?? null
            readonly property bool target: root.dropPlace?.name === modelData.name
            readonly property real progress: Math.max(0, Math.min(1, root.wave * 2.4 - index * 0.09))

            x: modelData.x
            y: modelData.y + 14 * (1 - progress)
            width: root.cellWidth
            height: root.cellHeight
            opacity: progress
            radius: 12
            color: target ? Qt.alpha(Theme.primary, 0.25) : cellMouse.containsMouse ? Theme.hover : Theme.card
            border.width: shownOn || target ? 2 : 1
            border.color: target || shownOn?.name === root.screenName ? Theme.primary : shownOn ? Qt.alpha(Theme.primary, 0.5) : Theme.border
            Behavior on color { ColorAnimation { duration: 150 } }

            Label {
                anchors.centerIn: parent
                text: cell.special ? "󰠮" : cell.modelData.name
                font.pixelSize: 38
                font.weight: Font.Bold
                color: Qt.alpha(Theme.text, 0.12)
            }
            MouseArea {
                id: cellMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.chosen({
                    afterClose: true,
                    run: () => Hyprland.dispatch(cell.special ? 'hl.dsp.workspace.toggle_special("magic")' : `hl.dsp.focus({ workspace = ${cell.modelData.name}, on_current_monitor = true })`)
                })
            }
        }
    }

    // Number, and the monitor a workspace is on right now
    Repeater {
        model: root.places
        Rectangle {
            id: badge
            required property var modelData
            required property int index
            readonly property HyprlandMonitor shownOn: Hyprland.monitors.values.find(m => m.activeWorkspace?.name === modelData.name) ?? null
            visible: index < 10 && (shownOn || Hyprland.workspaces.values.some(w => w.name === modelData.name))
            z: 4
            x: modelData.x + root.cellWidth - width - 8
            y: modelData.y + 8
            width: badgeText.implicitWidth + 14
            height: 24
            radius: 8
            opacity: root.wave
            color: shownOn?.name === root.screenName ? Theme.primary : Theme.surface
            Label {
                id: badgeText
                anchors.centerIn: parent
                text: (badge.shownOn ? (badge.shownOn.name.startsWith("eDP") ? "󰌢 " : "󰍹 ") : "") + badge.modelData.name
                font.pixelSize: 13
                font.weight: Font.Bold
                color: badge.shownOn?.name === root.screenName ? Theme.onPrimary : badge.shownOn ? Theme.primary : Theme.textDim
            }
        }
    }

    // ---- windows, above all workspaces so they can travel ----
    property var dropPlace: null
    Repeater {
        // Hyprland's own list, so a picture never changes its window: taking a new one
        // of a window that is just closing ends the whole shell
        model: Hyprland.toplevels
        Item {
            id: window
            required property HyprlandToplevel modelData
            readonly property HyprlandToplevel toplevel: modelData
            readonly property var item: MenuItems.windows.find(w => w.key === toplevel?.address) ?? null
            readonly property string workspace: toplevel?.workspace?.name ?? ""
            property string movedTo: "" // until Hyprland confirms the move
            onWorkspaceChanged: movedTo = ""
            // A moved window gets a new size, which ends its picture: take a new one
            readonly property string size: toplevel?.lastIpcObject.size?.join("x") ?? ""
            onSizeChanged: if (moving.running) restart.restart()
            readonly property var frame: root.frame(toplevel, movedTo || workspace)
            readonly property int match: root.items.findIndex(i => i.key === toplevel?.address)
            readonly property bool selected: match >= 0 && match === root.index

            x: frame.x + (drag.active ? drag.activeTranslation.x : 0)
            y: frame.y + (drag.active ? drag.activeTranslation.y : 0)
            width: frame.width
            height: frame.height
            z: drag.active ? 3 : selected ? 2 : toplevel?.lastIpcObject.floating ? 1 : 0
            visible: width > 0 && item !== null
            opacity: (match < 0 ? 0.18 : 1) * Math.max(0, Math.min(1, root.wave * 2.4 - 0.5))
            scale: drag.active ? 0.9 : 1
            Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
            Behavior on opacity { enabled: root.wave === 1; NumberAnimation { duration: 180 } }
            Behavior on x { enabled: !drag.active && root.wave === 1; NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
            Behavior on y { enabled: !drag.active && root.wave === 1; NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

            ClippingRectangle {
                anchors.fill: parent
                radius: 9
                color: Theme.surface
                border.width: window.selected ? 2 : 1
                border.color: window.selected ? Theme.primary : Theme.border
                ScreencopyView {
                    anchors.fill: parent
                    captureSource: restart.running ? null : window.toplevel?.wayland ?? null
                    live: false // the same goes for a live picture
                }
                Timer { id: restart; interval: 300 }
            }
            Rectangle {
                anchors { left: parent.left; bottom: parent.bottom; margins: 7 }
                width: 34
                height: 34
                radius: 10
                visible: parent.width > 50 && parent.height > 50
                color: window.selected ? Theme.primary : Theme.glass
                readonly property string path: window.item?.icon ? Quickshell.iconPath(window.item.icon, true) : ""
                IconImage { anchors.centerIn: parent; implicitSize: 24; source: parent.path; visible: parent.path }
                Label { anchors.centerIn: parent; visible: !parent.path; text: window.item?.glyph ?? ""; font.pixelSize: 18; color: window.selected ? Theme.onPrimary : Theme.text }
            }

            HoverHandler { cursorShape: Qt.PointingHandCursor }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onPositionChanged: if (window.match >= 0) root.hovered(window.match)
                onClicked: root.chosen(window.item)
            }
            DragHandler {
                id: drag
                target: null
                readonly property point pointer: window.mapToItem(root, centroid.position)
                onPointerChanged: if (active) root.dropPlace = root.placeAt(pointer.x, pointer.y)
                onActiveChanged: {
                    if (active)
                        return;
                    const place = root.dropPlace;
                    root.dropPlace = null;
                    if (place && place.name !== window.workspace)
                        window.drop(place.name);
                }
            }
            function drop(name: string): void {
                movedTo = name;
                root.move(toplevel, name);
            }
        }
    }
}
