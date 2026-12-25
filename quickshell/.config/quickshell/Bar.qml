import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import "popouts"

// Islands along the top of every monitor; an island grows into its panel. The window covers
// the whole screen, everything but the islands is masked and lets clicks through.
Scope {
    id: root

    property bool hidden: false

    // Island on a screen, for the cards that grow out of it
    function pillOn(screen: ShellScreen, name: string): Pill {
        const win = windows.instances.find(w => w.screen === screen) ?? windows.instances[0];
        return win?.pillNamed(name) ?? null;
    }

    IpcHandler {
        target: "bar"
        function toggle(): void { root.hidden = !root.hidden; }
    }
    // Opens a popout by name on the focused monitor:
    // dash, clock, media, traylist, audio, network, bluetooth, battery, cpu, memory, panel
    IpcHandler {
        target: "popout"
        function toggle(name: string): void {
            const bar = windows.instances.find(w => w.screen.name === Hyprland.focusedMonitor?.name) ?? windows.instances[0];
            bar?.toggleByName(name);
        }
    }

    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }

    Variants {
        model: Quickshell.screens
        Reserve {
            required property var modelData
            screen: modelData
            size: root.hidden ? 0 : Theme.barMargin + Theme.barHeight
        }
    }

    Variants {
        id: windows
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            readonly property bool hidden: root.hidden

            // ---- popout state ----
            property Item item: null      // bar entry the popout belongs to
            property Pill host: null      // the island it is on
            property string current: ""
            property bool open: false
            property bool pinned: false
            property Item hovered: null   // bar entry under the pointer
            property Item tipItem: null   // last entry with a tip, kept while its page fades out
            property SystemTrayItem trayItem: null // whose menu is shown

            function present(target: Item, name: string): void {
                closeTimer.stop();
                openTimer.stop();
                if (target.tip)
                    tipItem = target;
                item = target;
                host = target.pill;
                current = name;
                host.show(name);
                open = true;
            }
            function dismiss(): void {
                openTimer.stop();
                pinned = false;
                open = false;
            }
            function enter(target: Item): void {
                hovered = target;
                if (pinned)
                    return;
                closeTimer.stop();
                openTimer.interval = open ? 80 : 150;
                openTimer.restart();
            }
            // Moving to a neighbour can report its enter before our exit
            function exit(target: Item): void {
                if (hovered === target)
                    hovered = null;
                leave();
            }
            function stay(): void { closeTimer.stop(); }
            function leave(): void {
                if (hovered || (open && host.over))
                    return;
                openTimer.stop();
                if (!pinned)
                    closeTimer.restart();
            }
            function pin(target: Item, name: string): void {
                if (open && pinned && item === target && current === name)
                    return dismiss();
                pinned = true;
                present(target, name);
            }
            function toggleByName(name: string): void {
                const entries = [clockPill, musicPill, trayPill, statusPill, bellPill].filter(p => p.shown).reduce((all, p) => all.concat(Array.from(p.strip.children)), []);
                const target = name === "dash" ? clockItem : entries.find(c => c.popout === name && c.visible);
                if (target)
                    pin(target, name);
            }
            function pillNamed(name: string): Pill { return ({ clock: clockPill, bell: bellPill })[name]; }
            // The grown island lies over this one, which comes from another side
            function covers(pill: Pill): bool {
                return open && host !== pill && host.side !== pill.side && pill.x < host.goalX + host.goalWidth + 8 && pill.x + pill.width > host.goalX - 8;
            }

            Timer {
                id: openTimer
                onTriggered: {
                    const target = win.hovered, name = target?.popout || (target?.tip ? "tip" : "");
                    if (name)
                        win.present(target, name);
                    else
                        win.dismiss();
                }
            }
            Timer {
                id: closeTimer
                interval: 250
                onTriggered: win.dismiss()
            }

            readonly property var pages: ({
                clock: clockPopout, dash: dashPopout, media: mediaPopout, audio: audioPopout, network: networkPopout, bluetooth: bluetoothPopout, battery: batteryPopout,
                cpu: cpuPopout, memory: memoryPopout, panel: panelPopout, tip: tipPopout, traylist: trayList, tray: trayPopout
            })
            Component { id: dashPopout; DashPopout { bar: win } }
            Component { id: clockPopout; ClockPopout { bar: win } }
            Component { id: mediaPopout; Item { implicitWidth: 332; implicitHeight: 196; Media { anchors.fill: parent; anchors.margins: 12; active: true } } }
            Component { id: audioPopout; AudioPopout { bar: win } }
            Component { id: networkPopout; NetworkPopout { bar: win } }
            Component { id: bluetoothPopout; BluetoothPopout { bar: win } }
            Component { id: batteryPopout; BatteryPopout {} }
            Component { id: cpuPopout; CpuPopout {} }
            Component { id: memoryPopout; MemoryPopout {} }
            Component { id: panelPopout; PanelPopout { bar: win } }
            Component { id: trayList; TrayList { bar: win } }
            Component { id: trayPopout; TrayPopout { bar: win; menu: win.trayItem?.menu ?? null } }
            Component {
                id: tipPopout
                Item {
                    implicitWidth: tipLabel.implicitWidth + 32
                    implicitHeight: tipLabel.implicitHeight + 28
                    Label { id: tipLabel; anchors.centerIn: parent; text: win.tipItem?.tip ?? ""; color: Theme.textDim; lineHeight: 1.2 }
                }
            }

            // ---- window ----
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            mask: Region {
                Region { item: spacesPill }
                Region { item: musicPill }
                Region { item: titlePill }
                Region { item: trayPill }
                Region { item: clockPill }
                Region { item: bellPill }
                Region { item: statusPill }
            }

            WlrLayershell.namespace: "quickshell:bar"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: pinned ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

            HyprlandFocusGrab {
                windows: [win]
                active: win.pinned
                onCleared: win.dismiss()
            }

            Item {
                id: area
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: win.dismiss()

                readonly property real edge: 10 // in line with the windows
                // What the left side has for a title or a song
                readonly property real room: (width - clockPill.restWidth) / 2 - edge - spacesPill.restWidth - trayPill.restWidth - 40

                Pill {
                    id: spacesPill
                    bar: win
                    anchor: area.edge
                    pad: 4
                    Workspaces { screen: win.screen }
                }
                Pill {
                    id: musicPill
                    bar: win
                    anchor: spacesPill.x + spacesPill.span
                    shown: Players.current !== null
                    MusicItem { bar: win; room: Math.max(40, Math.min(200, area.room - 90)) }
                }
                Pill {
                    id: titlePill
                    readonly property real room: Math.min(300, area.room - musicPill.restWidth - 30)
                    bar: win
                    anchor: musicPill.x + musicPill.span
                    pad: 14
                    shown: title.text !== "" && !Players.playing && room > 60
                    Title {
                        id: title
                        // The other monitor keeps showing the window it had focused last
                        property HyprlandToplevel last: null
                        readonly property HyprlandWorkspace workspace: Hyprland.monitorFor(win.screen)?.activeWorkspace ?? null
                        readonly property HyprlandToplevel active: Hyprland.activeToplevel?.workspace === workspace ? Hyprland.activeToplevel : null
                        onActiveChanged: if (active) last = active
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, titlePill.room)
                        source: last?.workspace === workspace ? last : workspace
                        text: last && last.workspace === workspace ? last.title : workspace?.toplevels.values.length ? workspace.lastIpcObject.lastwindowtitle ?? "" : ""
                    }
                }
                Pill {
                    id: trayPill
                    bar: win
                    anchor: titlePill.x + titlePill.span
                    shown: SystemTray.items.values.length > 0
                    BarItem {
                        bar: win
                        popout: "traylist"
                        icon: "󰕰"
                        Badge { count: SystemTray.items.values.length }
                    }
                }

                Pill {
                    id: clockPill
                    bar: win
                    side: "center"
                    anchor: area.width / 2
                    BarItem {
                        id: clockItem
                        bar: win
                        popout: "clock" // on hover; a click opens the big panel
                        pinOnClick: false
                        onClicked: win.pin(this, "dash")
                        SystemClock { id: clock; precision: SystemClock.Minutes }
                        Label { anchors.verticalCenter: parent?.verticalCenter; text: Qt.formatTime(clock.date, "HH:mm"); font.pixelSize: 14; font.weight: Font.Bold }
                        Label { anchors.verticalCenter: parent?.verticalCenter; text: "• " + clock.date.toLocaleDateString(Qt.locale("en_US"), "ddd d"); font.pixelSize: 12; color: Theme.textDim }
                    }
                    BarItem {
                        readonly property var next: Timers.list[0] ?? null
                        bar: win
                        visible: next !== null
                        icon: "󰔛"
                        iconColor: Theme.primary
                        text: next ? Timers.left(next.end).replace(" min", "m").replace(/ /g, "") : ""
                        tip: Timers.list.map(t => `${t.label}  ${Timers.clock(t.end)}`).join("\n") + "\nRight click cancels the first"
                        onClicked: event => { if (event.button === Qt.RightButton) Timers.cancel(next); }
                    }
                }

                StatusPill { id: statusPill; bar: win; anchor: area.width - area.edge }
                Pill {
                    id: bellPill
                    bar: win
                    side: "right"
                    anchor: statusPill.x - 8
                    keep: true
                    stripShift: 16
                    BarItem {
                        bar: win
                        popout: "panel"
                        icon: Notifs.dnd ? "󰂛" : "󰂚"
                        iconColor: Notifs.list.length > 0 && !Notifs.dnd ? Theme.primary : Theme.textDim
                        onClicked: event => { if (event.button === Qt.RightButton) Notifs.dnd = !Notifs.dnd; }
                        Badge { count: Notifs.list.length; dim: Notifs.dnd }
                    }
                }
            }
        }
    }
}
