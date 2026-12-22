import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Wayland
import Quickshell.Widgets
import "popouts"

// Top bar, one window per monitor. Bar and popout are drawn as a single outline,
// so panels grow out of the bar. The window is taller than the bar; everything
// outside the outline is masked and lets clicks through.
Scope {
    id: root

    property bool hidden: false

    IpcHandler {
        target: "bar"
        function toggle(): void { root.hidden = !root.hidden; }
    }
    // Opens a popout by name on the focused monitor: clock, audio, network, battery, cpu, memory, panel
    IpcHandler {
        target: "popout"
        function toggle(name: string): void {
            const bar = windows.instances.find(w => w.screen.name === Hyprland.focusedMonitor?.name) ?? windows.instances[0];
            bar?.toggleByName(name);
        }
    }

    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }

    Variants {
        id: windows
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData

            // ---- popout state ----
            property Item item: null      // bar entry the popout belongs to
            property string current: ""   // popout being shown, "" once closed
            property bool open: false
            property bool pinned: false
            property bool animate: false
            property int duration: 420
            property Item hovered: null   // bar entry under the mouse

            function present(target: Item, name: string): void {
                closeTimer.stop();
                openTimer.stop();
                if (!open && pop.height < 1) {
                    animate = false; // start from the new entry, not from the last one
                    item = target;
                }
                animate = true;
                duration = 420;
                item = target;
                current = name;
                open = true;
            }
            function dismiss(): void {
                openTimer.stop();
                duration = 220;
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
            function leave(): void {
                if (hovered || popHover.hovered)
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
                const target = [clockItem, ...right.children].find(c => c.popout === name && c.visible);
                if (target)
                    pin(target, name);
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

            // ---- window ----
            screen: modelData
            anchors { top: true; left: true; right: true }
            implicitHeight: 900
            exclusionMode: ExclusionMode.Normal
            exclusiveZone: root.hidden ? 0 : 44
            color: "transparent"
            mask: Region {
                item: strip
                Region { item: pop }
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
                id: slide
                width: parent.width
                height: parent.height
                y: root.hidden ? -52 : 0
                focus: true
                Keys.onEscapePressed: win.dismiss()
                Behavior on y { NumberAnimation { duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curveStandard } }

                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        fillColor: Theme.glass
                        strokeColor: Theme.border
                        strokeWidth: 1
                        PathSvg {
                            path: {
                                const l = strip.x + 0.5, r = strip.x + strip.width - 0.5, t = strip.y + 0.5, b = strip.y + strip.height - 0.5, k = Theme.radius;
                                let drawer = "";
                                if (pop.height >= 1) {
                                    const c = Math.min(k, pop.height / 2);
                                    const pl = Math.max(pop.x, l + k + c), pr = Math.min(pop.x + pop.width, r - k - c), d = b + pop.height;
                                    drawer = `H ${pr + c} A ${c} ${c} 0 0 0 ${pr} ${b + c} V ${d - c} A ${c} ${c} 0 0 1 ${pr - c} ${d} H ${pl + c} A ${c} ${c} 0 0 1 ${pl} ${d - c} V ${b + c} A ${c} ${c} 0 0 0 ${pl - c} ${b}`;
                                }
                                return `M ${l + k} ${t} H ${r - k} A ${k} ${k} 0 0 1 ${r} ${t + k} V ${b - k} A ${k} ${k} 0 0 1 ${r - k} ${b} ${drawer} H ${l + k} A ${k} ${k} 0 0 1 ${l} ${b - k} V ${t + k} A ${k} ${k} 0 0 1 ${l + k} ${t} Z`;
                            }
                        }
                    }
                }

                // ---- popout ----
                Item {
                    id: pop

                    readonly property real itemX: win.item ? win.item.mapToItem(slide, 0, 0).x : 0
                    readonly property real itemWidth: win.item?.width ?? 0
                    readonly property real goalWidth: win.open ? content.implicitWidth : itemWidth
                    readonly property real edge: strip.x + 2 * Theme.radius + 1

                    y: strip.y + strip.height
                    width: goalWidth
                    height: win.open ? content.implicitHeight : 0
                    x: Math.max(edge, Math.min(slide.width - edge - goalWidth, itemX + (itemWidth - goalWidth) / 2))
                    clip: true

                    Behavior on x { enabled: win.animate; NumberAnimation { duration: win.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curveStandard } }
                    Behavior on width { enabled: win.animate; NumberAnimation { duration: win.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curveStandard } }
                    Behavior on height {
                        enabled: win.animate
                        NumberAnimation {
                            duration: win.duration
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: win.open ? Theme.curveOpen : Theme.curveStandard
                            onRunningChanged: if (!running && !win.open) win.current = ""
                        }
                    }

                    HoverHandler {
                        id: popHover
                        onHoveredChanged: hovered ? closeTimer.stop() : win.leave()
                    }

                    Loader {
                        id: content
                        anchors.horizontalCenter: parent.horizontalCenter
                        sourceComponent: ({
                            clock: clockPopout, media: mediaPopout, audio: audioPopout, network: networkPopout, battery: batteryPopout,
                            cpu: cpuPopout, memory: memoryPopout, panel: panelPopout, tip: tipPopout, tray: trayPopout
                        })[win.current] ?? null
                        opacity: win.open ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: win.open ? 260 : 120 } }
                        onLoaded: appear.restart()
                        NumberAnimation { id: appear; target: content.item; property: "opacity"; from: 0; to: 1; duration: 260; easing.type: Easing.OutCubic }
                    }

                    Component { id: clockPopout; ClockPopout { bar: win } }
                    Component { id: mediaPopout; Item { implicitWidth: 332; implicitHeight: 196; Media { anchors.fill: parent; anchors.margins: 12; active: true } } }
                    Component { id: audioPopout; AudioPopout { bar: win } }
                    Component { id: networkPopout; NetworkPopout { bar: win } }
                    Component { id: batteryPopout; BatteryPopout {} }
                    Component { id: cpuPopout; CpuPopout {} }
                    Component { id: memoryPopout; MemoryPopout {} }
                    Component { id: panelPopout; PanelPopout { bar: win } }
                    Component { id: trayPopout; TrayPopout { bar: win; menu: win.item?.trayItem?.menu ?? null } }
                    Component {
                        id: tipPopout
                        Item {
                            implicitWidth: tipLabel.implicitWidth + 32
                            implicitHeight: tipLabel.implicitHeight + 20
                            Label { id: tipLabel; anchors.centerIn: parent; text: win.item?.tip ?? ""; color: Theme.textDim; lineHeight: 1.2 }
                        }
                    }
                }

                // ---- bar ----
                Item {
                    id: strip
                    x: 10
                    y: 8
                    width: parent.width - 20
                    height: 36

                    Workspaces { id: workspaces; x: 10; screen: win.screen }

                    Label {
                        // The other monitor keeps showing the window it had focused last
                        property HyprlandToplevel last: null
                        readonly property HyprlandWorkspace workspace: Hyprland.monitorFor(win.screen)?.activeWorkspace ?? null
                        readonly property HyprlandToplevel active: Hyprland.activeToplevel?.workspace === workspace ? Hyprland.activeToplevel : null
                        onActiveChanged: if (active) last = active
                        anchors.left: workspaces.right
                        anchors.leftMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, 380, clockItem.x - workspaces.x - workspaces.width - 36)
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: last && last.workspace === workspace ? last.title : workspace?.toplevels.values.length ? workspace.lastIpcObject.lastwindowtitle ?? "" : ""
                        color: Theme.textDim
                    }

                    BarItem {
                        id: clockItem
                        anchors.horizontalCenter: parent.horizontalCenter
                        bar: win
                        popout: "clock"
                        implicitWidth: clockRow.implicitWidth + 24
                        SystemClock { id: clock; precision: SystemClock.Minutes }
                        Row {
                            id: clockRow
                            anchors.centerIn: parent
                            spacing: 14
                            Label { text: Qt.formatTime(clock.date, "HH:mm"); font.weight: Font.Bold }
                            Label { text: Qt.formatDate(clock.date, "ddd dd MMM"); color: Theme.outline }
                        }
                    }

                    Row {
                        id: right
                        anchors.right: parent.right
                        anchors.rightMargin: 8

                        BarItem {
                            readonly property var next: Timers.list[0] ?? null
                            bar: win
                            visible: next !== null
                            icon: "󰔛"
                            iconColor: Theme.primary
                            text: next ? Timers.left(next.end) : ""
                            tip: Timers.list.map(t => `${t.label}  ${Timers.clock(t.end)}`).join("\n") + "\nRight click cancels the first"
                            onClicked: event => { if (event.button === Qt.RightButton) Timers.cancel(next); }
                        }
                        // Only there while a program listens, films or records
                        Repeater {
                            model: [
                                { name: "Microphone", icon: "󰍬", users: Privacy.microphone },
                                { name: "Camera", icon: "󰄀", users: Privacy.camera },
                                { name: "Screen", icon: "󰍹", users: Privacy.screen }
                            ].filter(p => p.users.length)
                            BarItem {
                                id: use
                                required property var modelData
                                readonly property bool isMic: modelData.name === "Microphone"
                                readonly property var mic: Pipewire.defaultAudioSource?.audio ?? null
                                readonly property bool muted: isMic && (mic?.muted ?? false)
                                bar: win
                                icon: muted ? "󰍭" : modelData.icon
                                iconColor: muted ? Theme.outline : Theme.error
                                tip: modelData.name + (muted ? " muted, open in: " : " in use: ") + modelData.users.join(", ") + (isMic ? "\nClick to " + (muted ? "unmute" : "mute") : "")
                                onClicked: if (isMic && mic) mic.muted = !mic.muted
                                Rectangle {
                                    x: parent.width - 13
                                    y: 9
                                    width: 6
                                    height: 6
                                    radius: 3
                                    color: Theme.error
                                    visible: !use.muted
                                    SequentialAnimation on opacity {
                                        running: !use.muted
                                        loops: 4 // draws the eye, then rests: an endless blink would keep the bar repainting
                                        NumberAnimation { to: 0.2; duration: 500 }
                                        NumberAnimation { to: 1; duration: 500 }
                                    }
                                }
                            }
                        }
                        BarItem {
                            id: media
                            readonly property MprisPlayer player: Players.current
                            // Takes what the other entries leave; gone when that is too little (VPN up)
                            readonly property real room: strip.width - 8 - clockItem.x - clockItem.width - 16
                                - right.children.reduce((sum, c) => c === media || !c.visible ? sum : sum + c.width, 0)
                            bar: win
                            popout: "media"
                            pinOnClick: false
                            visible: player !== null && room > 90
                            maxTextWidth: Math.min(200, room - 44)
                            icon: Players.playing ? "󰝚" : "󰏤"
                            iconColor: textColor
                            textColor: Players.playing ? Theme.primary : Theme.outline
                            text: Players.clean(player?.trackTitle ?? "")
                            onClicked: event => event.button === Qt.LeftButton ? player.togglePlaying() : win.pin(this, "media")
                            onScrolled: d => d > 0 ? player.previous() : player.next()
                        }
                        BarItem {
                            bar: win
                            popout: "cpu"
                            icon: "󰻠"
                            text: Math.round(Sys.cpu * 100) + "%"
                            minTextWidth: 24
                        }
                        BarItem {
                            bar: win
                            popout: "memory"
                            icon: "󰍛"
                            text: Sys.memUsed.toFixed(1) + "G"
                        }
                        BarItem {
                            bar: win
                            visible: Sys.vpn !== null
                            icon: "󰖂"
                            iconColor: Theme.tertiary
                            textColor: Theme.tertiary
                            text: Sys.vpn?.ip ?? ""
                            tip: (Sys.vpn?.name ?? "") + "  click to copy"
                            onClicked: Quickshell.execDetached(["sh", "-c", 'printf %s "$1" | wl-copy && notify-send -t 2000 "VPN IP copied" "$1"', "sh", text])
                        }
                        BarItem {
                            readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired && d.connected)
                            readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi)?.networks.values.find(n => n.connected)
                            bar: win
                            popout: "network"
                            icon: wired ? "󰈀" : wifi ? ["󰤟", "󰤢", "󰤥", "󰤨"][Math.min(3, Math.floor(wifi.signalStrength * 4))] : "󰖪"
                            iconColor: wired || wifi ? Theme.outline : Theme.error
                            textColor: wired || wifi ? Theme.text : Theme.error
                            maxTextWidth: 110
                            text: wired ? wired.name : wifi ? wifi.name : "off"
                        }
                        BarItem {
                            readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
                            readonly property real level: audio?.volume ?? 0
                            bar: win
                            popout: "audio"
                            icon: audio?.muted ? "󰝟" : level < 0.34 ? "󰕿" : level < 0.67 ? "󰖀" : "󰕾"
                            text: audio?.muted ? "off" : Math.round(level * 100) + "%"
                            onClicked: event => { if (event.button === Qt.RightButton) audio.muted = !audio.muted; }
                            onScrolled: d => audio.volume = Math.max(0, Math.min(1, level + d * 0.05))
                        }
                        BarItem {
                            readonly property var battery: UPower.displayDevice
                            readonly property real level: battery.percentage
                            bar: win
                            popout: "battery"
                            visible: battery.isLaptopBattery
                            icon: !UPower.onBattery ? "󰂄" : ["󰁺", "󰁼", "󰁾", "󰂀", "󰁹"][Math.min(4, Math.floor(level * 5))]
                            iconColor: !UPower.onBattery ? Theme.primary : level <= 0.15 ? Theme.error : level <= 0.3 ? Theme.warning : Theme.outline
                            textColor: UPower.onBattery && level <= 0.15 ? Theme.error : UPower.onBattery && level <= 0.3 ? Theme.warning : Theme.text
                            text: Math.round(level * 100) + "%"
                        }
                        BarItem {
                            bar: win
                            visible: Sys.updates > 0
                            icon: "󰅢"
                            iconColor: Theme.tertiary
                            textColor: Theme.tertiary
                            text: Sys.updates
                            tip: Sys.updateList
                            onClicked: Quickshell.execDetached(["kitty", "--title", "PacUpdate", "sh", "-c", "sleep 0.1; yay -Syu; echo; echo Done - press enter to exit; read _; qs ipc call status updates"])
                        }

                        Item {
                            width: 13
                            height: 36
                            readonly property string popout: ""
                            Rectangle { anchors.centerIn: parent; width: 1; height: 16; color: Theme.border }
                        }

                        BarItem {
                            bar: win
                            icon: "󰖔"
                            iconColor: Sys.nightLight ? Theme.primary : Theme.outline
                            tip: "Night light " + (Sys.nightLight ? "on" : "off")
                            onClicked: Quickshell.execDetached([Sys.scripts + "/screen-filter.sh", "warm"])
                        }
                        BarItem {
                            bar: win
                            icon: "󰂵"
                            iconColor: Sys.ebook ? Theme.primary : Theme.outline
                            tip: "E-book mode " + (Sys.ebook ? "on" : "off")
                            onClicked: Quickshell.execDetached([Sys.scripts + "/screen-filter.sh", "grayscale"])
                        }
                        BarItem {
                            bar: win
                            icon: Sys.caffeine ? "󰅶" : "󰒲"
                            iconColor: Sys.caffeine ? Theme.primary : Theme.outline
                            tip: Sys.caffeine ? "Caffeine on: screen stays awake" : "Caffeine off"
                            onClicked: Quickshell.execDetached([Sys.scripts + "/caffeine.sh", "toggle"])
                        }
                        BarItem {
                            bar: win
                            popout: "panel"
                            icon: Notifs.dnd ? "󰂛" : "󰂚"
                            iconColor: Notifs.list.length > 0 && !Notifs.dnd ? Theme.primary : Theme.textDim
                            text: Notifs.list.length || ""
                            onClicked: event => { if (event.button === Qt.RightButton) Notifs.dnd = !Notifs.dnd; }
                        }

                        Repeater {
                            model: SystemTray.items
                            BarItem {
                                id: trayEntry
                                required property SystemTrayItem modelData
                                readonly property SystemTrayItem trayItem: modelData
                                bar: win
                                tip: modelData.tooltipTitle || modelData.title || modelData.id
                                implicitWidth: 28
                                IconImage { anchors.centerIn: parent; implicitSize: 16; source: trayEntry.modelData.icon }
                                onClicked: event => {
                                    if (event.button === Qt.MiddleButton)
                                        modelData.secondaryActivate();
                                    else if (modelData.hasMenu && (event.button === Qt.RightButton || modelData.onlyMenu))
                                        win.pin(trayEntry, "tray");
                                    else
                                        modelData.activate();
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
