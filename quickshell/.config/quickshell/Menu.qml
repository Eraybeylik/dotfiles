import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets

// One menu for apps, windows, clipboard, web, shortcuts and system actions.
// Look inspired by ilyamiro/serpantinum. Toggle: qs ipc call menu toggle <page>
Scope {
    id: root

    property string page: "apps"
    property bool open: false
    property bool mounted: false // stays true until the closing animation ends
    property var pending: null // runs once the menu is off the screen

    // Hyprland ignores a window focus request while the menu holds the keyboard
    onMountedChanged: if (!mounted && pending) afterClose.restart()
    Timer {
        id: afterClose
        interval: 30
        onTriggered: {
            const run = root.pending;
            root.pending = null;
            run?.();
        }
    }
    readonly property int ready: MenuItems.apps.length // builds the app list before the first use
    signal advance // the same shortcut again while the window list is open

    function go(name: string): void {
        MenuItems.refresh(name);
        page = name;
    }

    IpcHandler {
        target: "menu"
        function toggle(page: string): string {
            if (!MenuItems.pages.some(p => p.id === page))
                return "unknown page: " + page;
            if (root.open && root.page === page) {
                page === "windows" ? root.advance() : root.open = false;
                return "";
            }
            root.pending = null;
            root.go(page);
            root.mounted = true;
            root.open = true;
            return "";
        }
    }

    FileView { id: wallpaper; path: MenuItems.home + "/.cache/last_wallpaper"; watchChanges: true; onFileChanged: reload(); printErrors: false }

    LazyLoader {
        active: root.mounted

        PanelWindow {
            id: win

            readonly property var info: MenuItems.pages.find(p => p.id === root.page)
            readonly property string kind: ({ windows: "map", system: "tile" })[root.page] ?? "row"
            readonly property int columns: ({ map: 1, tile: 5, row: 1 })[kind]
            readonly property int cellHeight: ({ map: 54, tile: 104, row: 54 })[kind]
            readonly property var items: MenuItems.list(root.page, input.text)
            property int index: 0
            property real reveal: 0
            property real wave: 0 // entries appear one row after another
            property bool typing: false // entries move and fade only while searching, not on a page change
            property bool wiping: false // Alt+Delete asks once more

            onItemsChanged: index = Math.max(0, Math.min(index, items.length - 1))

            function select(i: int): void {
                if (!items.length)
                    return;
                index = Math.max(0, Math.min(items.length - 1, i));
                view.positionViewAtIndex(index, GridView.Contain);
            }
            function run(i: int): void { launch(items[i]); }
            function launch(item: var): void {
                if (!item?.run)
                    return;
                root.pending = item.afterClose ? item.run : null;
                root.open = false;
                if (!item.afterClose)
                    item.run();
            }
            function turn(step: int): void {
                const n = MenuItems.pages.length;
                root.go(MenuItems.pages[(MenuItems.pages.indexOf(info) + step + n) % n].id);
            }
            function entrance(i: int): real {
                const row = Math.floor(i / columns) - Math.floor(view.contentY / cellHeight);
                const p = Math.max(0, Math.min(1, wave * 2.2 - Math.max(0, Math.min(10, row)) * 0.12));
                return 1 - Math.pow(1 - p, 3);
            }

            screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "quickshell:menu"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            Component.onCompleted: { reveal = 1; waving.restart(); ready.restart(); }
            Timer { id: ready; interval: 60; onTriggered: win.typing = true }
            Connections {
                target: root
                function onOpenChanged(): void {
                    win.reveal = root.open ? 1 : 0;
                    if (root.open)
                        reset();
                }
                function onPageChanged(): void { reset(); }
                function onAdvance(): void { win.select((win.index + 1) % Math.max(1, win.items.length)); }
                function reset(): void {
                    win.typing = false;
                    ready.restart();
                    input.text = "";
                    win.index = 0;
                    win.wiping = false;
                    view.positionViewAtBeginning();
                    waving.restart();
                }
            }
            NumberAnimation { id: waving; target: win; property: "wave"; from: 0; to: 1; duration: 700 }
            Behavior on reveal {
                NumberAnimation {
                    duration: root.open ? Theme.move : Theme.fadeFast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: root.open ? Theme.curveOpen : Theme.curveStandard
                    onRunningChanged: if (!running && !root.open) root.mounted = false
                }
            }

            // Below the blur threshold: only the panel itself is glass
            Rectangle { anchors.fill: parent; color: "black"; opacity: 0.25 * Math.min(1, win.reveal) }
            MouseArea { anchors.fill: parent; onClicked: root.open = false }

            ClippingRectangle {
                id: panel
                anchors.horizontalCenter: parent.horizontalCenter
                y: Math.round(parent.height * 0.14) + 30 * (1 - win.reveal)
                width: win.kind === "map" ? 1480 : 700
                height: hero.height + tabs.height + body.height + footer.height + 26
                radius: 22
                color: Theme.glass
                border.width: 1
                border.color: Theme.border
                opacity: Math.min(1, win.reveal * 1.2)
                scale: 0.93 + 0.07 * win.reveal
                transformOrigin: Item.Top
                Behavior on width { Glide {} }

                MouseArea { anchors.fill: parent } // clicks beside the entries do not close

                // ---- wallpaper, search and penguin ----
                Item {
                    id: hero
                    width: parent.width
                    height: 150

                    Image {
                        anchors.fill: parent
                        source: wallpaper.text().trim() ? "file://" + MenuItems.home + "/.cache/wallpreview/" + encodeURIComponent(wallpaper.text().trim().split("/").pop()) + ".jpg" : ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                    Rectangle {
                        anchors.fill: parent
                        gradient: Gradient {
                            GradientStop { position: 0; color: Qt.alpha(Theme.surface, 0.1) }
                            GradientStop { position: 0.55; color: Qt.alpha(Theme.surface, 0.55) }
                            GradientStop { position: 1; color: Theme.surface }
                        }
                    }

                    // Stands on the search field and hops with every letter
                    PixelArt {
                        id: penguin
                        property real hop: 0
                        property bool blink: false
                        anchors.right: field.right
                        anchors.rightMargin: 22
                        y: field.y - height + 1 + (1 - Math.min(1, win.wave * 3)) * 40 - hop
                        source: Qt.resolvedUrl("sprites/penguin.png")
                        cell: Qt.size(12, 12)
                        factor: 4
                        frame: hop > 1 ? 2 : blink ? 3 : 0
                        SequentialAnimation {
                            id: hopping
                            NumberAnimation { target: penguin; property: "hop"; to: 9; duration: 90; easing.type: Easing.OutQuad }
                            NumberAnimation { target: penguin; property: "hop"; to: 0; duration: 130; easing.type: Easing.InQuad }
                        }
                        Timer { interval: penguin.blink ? 140 : 2600; running: true; repeat: true; onTriggered: penguin.blink = !penguin.blink }
                    }

                    Rectangle {
                        id: field
                        x: 16
                        y: parent.height - height - 6
                        width: parent.width - 32
                        height: 52
                        radius: 16
                        color: Qt.tint(Theme.surface, Theme.hover)
                        border.width: 1
                        border.color: input.text ? Theme.primary : Theme.border
                        Behavior on border.color { ColorFade {} }

                        Label { id: glass; x: 18; anchors.verticalCenter: parent.verticalCenter; text: win.info.glyph; font.pixelSize: 20; color: Theme.primary }
                        TextInput {
                            id: input
                            anchors { left: glass.right; right: parent.right; leftMargin: 14; rightMargin: 18; verticalCenter: parent.verticalCenter }
                            focus: true
                            clip: true
                            color: Theme.text
                            selectionColor: Theme.primary
                            selectedTextColor: Theme.onPrimary
                            font.family: Theme.font
                            font.pixelSize: 16
                            onTextEdited: { MenuItems.calculate(text); win.index = 0; win.wiping = false; view.positionViewAtBeginning(); hopping.restart(); }

                            Label { visible: !parent.text; text: win.info.hint; font.pixelSize: 16; color: Theme.outline }

                            Keys.onPressed: event => {
                                const grid = win.columns > 1;
                                const ctrl = event.modifiers & Qt.ControlModifier;
                                const way = { [Qt.Key_Left]: [-1, 0], [Qt.Key_Right]: [1, 0], [Qt.Key_Up]: [0, -1], [Qt.Key_Down]: [0, 1] }[event.key];
                                if (win.kind === "map" && way) {
                                    win.index = map.item.neighbor(win.index, way[0], way[1]);
                                    event.accepted = true;
                                    return;
                                }
                                event.accepted = true;
                                switch (event.key) {
                                case Qt.Key_Escape: input.text ? input.text = "" : root.open = false; break;
                                case Qt.Key_Tab: win.turn(1); break;
                                case Qt.Key_Backtab: win.turn(-1); break;
                                case Qt.Key_Down: win.select(win.index + win.columns); break;
                                case Qt.Key_Up: win.select(win.index - win.columns); break;
                                case Qt.Key_PageDown: win.select(win.index + 7 * win.columns); break;
                                case Qt.Key_PageUp: win.select(win.index - 7 * win.columns); break;
                                case Qt.Key_Return: case Qt.Key_Enter:
                                    // Ctrl+Enter on the web page searches even if a site matches
                                    win.run(ctrl && root.page === "web" ? win.items.length - 1 : win.index);
                                    break;
                                case Qt.Key_Left: grid ? win.select(win.index - 1) : event.accepted = false; break;
                                case Qt.Key_Right: grid ? win.select(win.index + 1) : event.accepted = false; break;
                                case Qt.Key_Delete:
                                    if (root.page !== "clipboard" || !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier))) {
                                        event.accepted = false;
                                    } else if (ctrl) {
                                        if (win.items.length) MenuItems.clipDelete(win.items[win.index]);
                                    } else if (win.wiping) {
                                        MenuItems.clipWipe();
                                        win.wiping = false;
                                    } else {
                                        win.wiping = true;
                                    }
                                    break;
                                default: event.accepted = false;
                                }
                            }
                        }
                    }
                }

                // ---- pages ----
                Rectangle {
                    id: tabs
                    x: 16
                    y: hero.height + 6
                    width: parent.width - 32
                    height: 40
                    radius: 13
                    color: Theme.card
                    readonly property real part: (width - 8) / MenuItems.pages.length

                    Rectangle {
                        x: 4 + tabs.part * MenuItems.pages.indexOf(win.info)
                        y: 4
                        width: tabs.part
                        height: parent.height - 8
                        radius: 10
                        color: Theme.primary
                        Behavior on x { Move { duration: Theme.moveFast } }
                    }
                    Row {
                        x: 4
                        height: parent.height
                        Repeater {
                            model: MenuItems.pages
                            Item {
                                id: tab
                                required property var modelData
                                readonly property bool current: modelData.id === root.page
                                width: tabs.part
                                height: tabs.height
                                Ripple { area: tabMouse; anchors.margins: 4 }
                                Row {
                                    anchors.centerIn: parent
                                    spacing: 7
                                    Repeater {
                                        model: [tab.modelData.glyph, tab.modelData.name]
                                        Label {
                                            required property string modelData
                                            required property int index
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: modelData
                                            font.pixelSize: index ? 12 : 15
                                            font.weight: tab.current ? Font.Bold : Font.Medium
                                            color: tab.current ? Theme.onPrimary : tabMouse.containsMouse ? Theme.text : Theme.textDim
                                            Behavior on color { ColorFade {} }
                                        }
                                    }
                                }
                                MouseArea { id: tabMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.go(tab.modelData.id) }
                            }
                        }
                    }
                }

                // ---- entries ----
                Item {
                    id: body
                    x: 16
                    y: tabs.y + tabs.height + 10
                    width: parent.width - 32
                    height: win.kind === "map" ? map.implicitHeight : Math.max(120, Math.min(8 * 54, Math.ceil(win.items.length / win.columns) * win.cellHeight))
                    Behavior on height { Glide {} }

                    Column {
                        anchors.centerIn: parent
                        visible: win.items.length === 0 && win.kind !== "map"
                        spacing: 8
                        Label { anchors.horizontalCenter: parent.horizontalCenter; text: "󰍉"; font.pixelSize: 26; color: Theme.outline }
                        Label { text: "Nothing here"; color: Theme.outline }
                    }

                    Loader {
                        id: map
                        active: win.kind === "map"
                        width: 1448 // final width, so the map does not reflow while the panel grows
                        anchors.horizontalCenter: parent.horizontalCenter
                        sourceComponent: WorkspaceMap {
                            items: win.items
                            index: win.index
                            wave: win.wave
                            screenName: win.screen?.name ?? ""
                            onHovered: i => win.index = i
                            onChosen: item => win.launch(item)
                        }
                    }

                    GridView {
                        id: view
                        visible: win.kind !== "map"
                        anchors.fill: parent
                        clip: true
                        cellWidth: Math.floor(width / win.columns)
                        cellHeight: win.cellHeight
                        boundsBehavior: Flickable.StopAtBounds
                        model: ScriptModel { values: win.kind === "map" ? [] : win.items }

                        add: Transition {
                            enabled: win.typing
                            Fade { property: "shown"; from: 0; to: 1 }
                        }
                        remove: Transition {
                            enabled: win.typing
                            Fade { property: "shown"; to: 0; duration: Theme.fadeFast }
                        }
                        displaced: Transition {
                            enabled: win.typing
                            Glide { properties: "x,y"; duration: Theme.glideFast }
                            Fade { property: "shown"; to: 1; duration: Theme.fadeFast } // an interrupted add
                        }
                        move: displaced

                        // Glides from entry to entry
                        Rectangle {
                            parent: view.contentItem
                            z: -1
                            visible: win.items.length > 0
                            x: (win.index % win.columns) * view.cellWidth + 2
                            y: Math.floor(win.index / win.columns) * view.cellHeight + 2
                            width: view.cellWidth - 4
                            height: view.cellHeight - 4
                            radius: 14
                            color: Qt.alpha(Theme.primary, 0.16)
                            border.width: 1
                            border.color: Qt.alpha(Theme.primary, 0.35)
                            Behavior on x { Glide { duration: Theme.glideFast } }
                            Behavior on y { Glide { duration: Theme.glideFast } }
                        }

                        delegate: MenuCard {
                            required property var modelData
                            required property int index
                            item: modelData
                            kind: win.kind
                            width: view.cellWidth
                            height: view.cellHeight
                            selected: index === win.index
                            progress: win.entrance(index)
                            Ripple { area: entryMouse; anchors.margins: 2; radius: 14; color: Theme.primary; z: -1 }

                            MouseArea {
                                id: entryMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onPositionChanged: win.index = parent.index
                                onClicked: win.run(parent.index)
                            }
                        }
                    }
                }

                // ---- footer ----
                RowLayout {
                    id: footer
                    x: 22
                    y: body.y + body.height + 4
                    width: parent.width - 44
                    height: 30
                    Label {
                        Layout.fillWidth: true
                        font.pixelSize: 11
                        color: win.wiping ? Theme.error : Theme.outline
                        text: win.wiping ? "Alt+Del again deletes the whole clipboard history"
                            : (root.page === "keys" ? "" : root.page === "clipboard" ? "Enter copy   " : "Enter open   ") + "Tab next page   Esc close"
                                + (root.page === "windows" ? "   Drag a window to move it" : root.page === "clipboard" ? "   Ctrl+Del delete   Alt+Del clear" : root.page === "web" ? "   Ctrl+Enter search" : "")
                    }
                    Label {
                        visible: win.kind === "map"
                        Layout.maximumWidth: 700
                        text: win.items[win.index]?.name ?? "No window"
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        font.pixelSize: 12
                        font.weight: Font.Bold
                    }
                    Item { visible: win.kind === "map"; Layout.fillWidth: true }
                    Label { font.pixelSize: 11; color: Theme.outline; text: win.items.length ? `${win.index + 1} / ${win.items.length}` : "" }
                }
            }
        }
    }
}
