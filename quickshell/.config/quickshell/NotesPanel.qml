import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

// Sticky notes, ready to type. They open when the pointer rests in the bottom right
// corner of a screen, or with: qs ipc call notes toggle
Scope {
    id: root

    property bool open: false
    property bool mounted: false // stays true until the closing animation ends

    property bool held: false // in use: leaving with the pointer no longer closes it
    property ShellScreen screen: null
    property double closedAt: 0

    onOpenChanged: if (!open) Notes.tidy()
    onMountedChanged: if (!mounted) closedAt = Date.now()

    function show(on: ShellScreen): void {
        if (open)
            return;
        Notes.add();
        if (!mounted)
            screen = on;
        mounted = true;
        open = true;
    }

    IpcHandler {
        target: "notes"
        function toggle(): void {
            if (root.open)
                root.open = false;
            else
                root.show(Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]);
        }
    }

    // The corner itself: a thin strip, below fullscreen windows
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: edge
            required property ShellScreen modelData
            screen: modelData
            anchors { right: true; bottom: true }
            implicitWidth: 4
            implicitHeight: 160
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "quickshell:notes-edge"
            WlrLayershell.layer: WlrLayer.Top

            Rectangle {
                anchors.fill: parent
                radius: 2
                color: Theme.primary
                opacity: dwell.running ? 1 : 0
                Behavior on opacity { Fade { duration: Theme.fadeFast } }
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                // Not again when the panel just closed under a resting pointer
                onEntered: if (Date.now() - root.closedAt > 300) dwell.start()
                onExited: dwell.stop()
            }
            // Long enough not to open while crossing to the next screen
            Timer { id: dwell; interval: 200; onTriggered: root.show(edge.modelData) }
        }
    }

    LazyLoader {
        active: root.mounted

        PanelWindow {
            id: win

            property real reveal: 0

            function focusNote(i: int): void { notes.itemAt(Math.max(0, Math.min(notes.count - 1, i)))?.edit(); }
            function create(): void {
                root.held = true;
                Notes.add();
                focusNote(0);
            }
            function remove(i: int): void {
                Notes.remove(i);
                notes.count ? focusNote(i) : create();
            }

            screen: root.screen
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "quickshell:notes"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            Component.onCompleted: { reveal = 1; focusNote(0); root.held = false; }
            Connections {
                target: root
                function onOpenChanged(): void {
                    win.reveal = root.open ? 1 : 0;
                    if (root.open) {
                        win.focusNote(0);
                        root.held = false;
                    }
                }
            }
            Behavior on reveal {
                NumberAnimation {
                    duration: root.open ? Theme.move : Theme.glide
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: root.open ? Theme.curveOpen : Theme.curveStandard
                    onRunningChanged: if (!running && !root.open) root.mounted = false
                }
            }

            MouseArea { anchors.fill: parent; onClicked: root.open = false }

            // The panel with some room around it: brushing past the border is not leaving
            Item {
                anchors { bottom: parent.bottom; right: parent.right }
                width: panel.width + 90
                height: panel.height + 90
                HoverHandler {
                    onHoveredChanged: {
                        if (!hovered)
                            return leaving.start();
                        leaving.stop();
                        root.show(root.screen); // came back while it was sliding away
                    }
                }
            }
            Timer { id: leaving; interval: 1500; onTriggered: if (!root.held) root.open = false }

            Drawer {
                x: room.x + panel.x
                y: panel.y
                width: room.width - panel.x
                height: panel.height
                corner: "bottom"
            }
            // Cuts the panel off at the frame while it slides
            Item {
                id: room
                width: parent.width - Sys.inset(win.screen)
                height: parent.height - Sys.inset(win.screen)
                clip: true

                Item {
                    id: panel
                    readonly property real limit: parent.height - 72
                    readonly property real wanted: Math.min(limit, column.height + 102)
                    width: 380
                    height: wanted
                    Behavior on height { Glide {} }
                    anchors.bottom: parent.bottom
                    x: parent.width - width * win.reveal
                    // Fades while it waits, so the closing never comes as a surprise
                    states: State {
                        name: "fading"
                        when: !root.held && (leaving.running || !root.open)
                        PropertyChanges { panel.opacity: 0.4 }
                    }
                    transitions: [
                        Transition { to: "fading"; NumberAnimation { property: "opacity"; duration: 1300; easing.type: Easing.InQuad } },
                        Transition { to: ""; Fade { property: "opacity"; duration: Theme.fadeFast } }
                    ]
                    MouseArea { anchors.fill: parent }

                    Label { x: 20; y: 21; text: "Notes"; font.pixelSize: 17; font.weight: Font.Bold }
                    Row {
                        anchors { right: parent.right; rightMargin: 14; top: parent.top; topMargin: 14 }
                        spacing: 6
                        TextButton {
                            visible: Notes.removed !== null
                            text: "Undo delete"
                            onClicked: { const i = Notes.removed.index; Notes.restore(); win.focusNote(i); }
                        }
                        IconButton { icon: "󰐕"; filled: true; onClicked: win.create() }
                    }

                    Flickable {
                        id: flick
                        anchors { fill: parent; topMargin: 62; bottomMargin: 40; leftMargin: 14; rightMargin: 14 }
                        contentHeight: column.height
                        boundsBehavior: Flickable.StopAtBounds
                        clip: true

                        // Keeps the line being typed on the screen
                        function show(top: real, bottom: real): void {
                            const room = panel.limit - 102; // `height` is still growing
                            if (top < contentY)
                                contentY = Math.max(0, top);
                            else if (bottom > contentY + room)
                                contentY = bottom - room;
                        }

                        Column {
                            id: column
                            width: parent.width
                            spacing: 10
                            move: Transition { Glide { property: "y" } }

                            Repeater {
                                id: notes
                                model: Notes.list
                                Rectangle {
                                    id: note
                                    required property int index
                                    required property string body
                                    required property int tint
                                    required property double time
                                    readonly property color paint: Notes.tints[tint]

                                    function edit(): void {
                                        area.forceActiveFocus();
                                        area.cursorPosition = area.length;
                                    }

                                    width: column.width
                                    height: Math.max(56, area.implicitHeight) + 50
                                    radius: Theme.radius
                                    color: Qt.tint(Theme.surface, Qt.alpha(paint, area.activeFocus ? 0.24 : 0.15))
                                    border.width: 1
                                    border.color: Qt.alpha(paint, area.activeFocus ? 0.9 : 0.3)
                                    Behavior on color { ColorFade {} }
                                    Behavior on border.color { ColorFade {} }

                                    Fade on opacity { from: 0; to: 1 }

                                    HoverHandler { id: hover }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.IBeamCursor; onClicked: { root.held = true; note.edit(); } }

                                    TextEdit {
                                        id: area
                                        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
                                        Component.onCompleted: text = note.body
                                        onTextChanged: Notes.edit(note.index, text)
                                        textFormat: TextEdit.PlainText
                                        wrapMode: TextEdit.Wrap
                                        selectByMouse: true
                                        color: Theme.text
                                        selectionColor: note.paint
                                        selectedTextColor: Theme.surface
                                        font.family: Theme.font
                                        font.pixelSize: 14
                                        renderType: Text.NativeRendering
                                        onCursorPositionChanged: root.held = true
                                        onCursorRectangleChanged: if (activeFocus) flick.show(note.y + cursorRectangle.y, note.y + cursorRectangle.y + cursorRectangle.height + 50)
                                        Keys.onPressed: event => {
                                            const ctrl = event.modifiers & Qt.ControlModifier;
                                            event.accepted = true;
                                            if (event.key === Qt.Key_Escape) root.open = false;
                                            else if (event.key === Qt.Key_Tab) win.focusNote((note.index + 1) % notes.count);
                                            else if (event.key === Qt.Key_Backtab) win.focusNote((note.index + notes.count - 1) % notes.count);
                                            else if (ctrl && event.key === Qt.Key_N) win.create();
                                            else if (ctrl && event.key === Qt.Key_D) win.remove(note.index);
                                            else event.accepted = false;
                                        }
                                        Label { visible: !area.length; text: "Write something"; font.pixelSize: 14; color: Theme.outline }
                                    }

                                    Label {
                                        anchors { left: parent.left; bottom: parent.bottom; leftMargin: 14; bottomMargin: 11 }
                                        text: Qt.formatDateTime(new Date(note.time), "dd MMM HH:mm")
                                        font.pixelSize: 11
                                        color: Theme.textDim
                                    }
                                    Row {
                                        anchors { right: parent.right; bottom: parent.bottom; rightMargin: 8; bottomMargin: 6 }
                                        spacing: 2
                                        opacity: hover.hovered || area.activeFocus ? 1 : 0
                                        Behavior on opacity { Fade { duration: Theme.fadeFast } }
                                        Repeater {
                                            model: Notes.tints
                                            Item {
                                                id: dot
                                                required property color modelData
                                                required property int index
                                                width: 20
                                                height: 26
                                                Rectangle {
                                                    anchors.centerIn: parent
                                                    width: dot.index === note.tint ? 13 : 9
                                                    height: width
                                                    radius: width / 2
                                                    color: dot.modelData
                                                    Behavior on width { Glide { duration: Theme.glideFast } }
                                                }
                                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Notes.paint(note.index, dot.index) }
                                            }
                                        }
                                        IconButton { icon: "󰩹"; iconSize: 14; implicitWidth: 28; implicitHeight: 26; onClicked: win.remove(note.index) }
                                    }
                                }
                            }
                        }
                    }
                    Label {
                        anchors { left: parent.left; bottom: parent.bottom; leftMargin: 20; bottomMargin: 14 }
                        text: "Ctrl+N new   Ctrl+D delete   Tab next   Esc close"
                        font.pixelSize: 11
                        color: Theme.outline
                    }
                }
            }
        }
    }
}
