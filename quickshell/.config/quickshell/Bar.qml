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

// Frame around every monitor with the bar on its left side. Frame, bar and popout are
// drawn as a single outline, so panels grow out of the bar. The window covers the whole
// screen; everything but bar and popout is masked and lets clicks through.
Scope {
    id: root

    property bool hidden: false

    IpcHandler {
        target: "bar"
        function toggle(): void { root.hidden = !root.hidden; }
    }
    // Opens a popout by name on the focused monitor: dash, clock, audio, network, battery, cpu, memory, panel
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
        Scope {
            id: sides
            required property var modelData
            Reserve { screen: sides.modelData; side: "left"; size: root.hidden ? Theme.frame : Theme.barWidth }
            Reserve { screen: sides.modelData; side: "right" }
            Reserve { screen: sides.modelData; side: "top" }
            Reserve { screen: sides.modelData; side: "bottom" }
        }
    }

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
            property Loader page: pageA   // the one of the two pages in front
            property Item tipItem: null    // last entries with a tip or a tray menu,
            property Item trayItem: null   // kept while their page fades out

            onCurrentChanged: {
                if (current && page.name && page.name !== current)
                    page = page === pageA ? pageB : pageA;
                page.name = current;
            }
            onItemChanged: {
                if (item?.tip)
                    tipItem = item;
                if (item?.trayItem)
                    trayItem = item;
            }
            property bool pinned: false
            property bool animate: false
            property int duration: Theme.move
            property int heading: 0       // 1 down, -1 up: that edge of a moving popout leads
            property Item hovered: null   // bar entry under the mouse

            function present(target: Item, name: string): void {
                closeTimer.stop();
                openTimer.stop();
                if (!open && pop.width < 1) {
                    animate = false; // start from the new entry, not from the last one
                    item = target;
                }
                animate = true;
                duration = Theme.move;
                heading = open && item !== target ? Math.sign(target.mapToItem(slide, 0, 0).y - pop.itemY) : 0;
                item = target;
                current = name;
                open = true;
            }
            function dismiss(): void {
                openTimer.stop();
                duration = Theme.glideFast;
                heading = 0;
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
                const target = name === "dash" ? clockItem : [clockItem, ...status.children].find(c => c.popout === name && c.visible);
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
            property real side: root.hidden ? Theme.frame : Theme.barWidth // inner edge of the left side
            Behavior on side { Glide {} }
            property bool trayOpen: false
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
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
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: win.dismiss()

                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        fillColor: Theme.glass
                        strokeColor: Theme.border
                        strokeWidth: 1
                        fillRule: ShapePath.OddEvenFill
                        PathSvg {
                            // Screen edge (just outside, so its stroke stays hidden), then the opening for the windows
                            path: {
                                const l = win.side + 0.5, t = Theme.frame - 0.5, r = slide.width - Theme.frame + 0.5, b = slide.height - Theme.frame + 0.5, k = Theme.frameRadius;
                                let start = `${l + k} ${t}`, bottom = `H ${l + k} A ${k} ${k} 0 0 1 ${l} ${b - k}`, side = "", top = `V ${t + k} A ${k} ${k} 0 0 1 ${start}`;
                                if (pop.width >= 1) {
                                    const c = Math.min(Theme.radius, pop.width / 2), pt = pop.y, pb = pop.y + pop.height, d = l + pop.width;
                                    // A popout close to the top or bottom takes over that corner
                                    if (pop.atBottom)
                                        bottom = `H ${d + k} A ${k} ${k} 0 0 1 ${d} ${b - k}`;
                                    else
                                        side = `V ${pb + c} A ${c} ${c} 0 0 1 ${l + c} ${pb} H ${d - c} A ${c} ${c} 0 0 0 ${d} ${pb - c}`;
                                    if (pop.atTop) {
                                        start = `${d + k} ${t}`;
                                        top = `V ${t + k} A ${k} ${k} 0 0 1 ${start}`;
                                    } else {
                                        side += ` V ${pt + c} A ${c} ${c} 0 0 0 ${d - c} ${pt} H ${l + c} A ${c} ${c} 0 0 1 ${l} ${pt - c}`;
                                    }
                                }
                                return `M -2 -2 H ${slide.width + 2} V ${slide.height + 2} H -2 Z `
                                    + `M ${start} H ${r - k} A ${k} ${k} 0 0 1 ${r} ${t + k} V ${b - k} A ${k} ${k} 0 0 1 ${r - k} ${b} ${bottom} ${side} ${top} Z`;
                            }
                        }
                    }
                }

                // ---- popout ----
                Item {
                    id: pop

                    readonly property real itemY: win.item ? win.item.mapToItem(slide, 0, 0).y : 0
                    readonly property real itemHeight: win.item?.height ?? 0
                    readonly property real goalHeight: win.open ? win.page.implicitHeight : itemHeight
                    readonly property real edge: Theme.frame + Theme.frameRadius + Theme.radius // room for the corner
                    readonly property real wantedY: itemY + (itemHeight - goalHeight) / 2
                    readonly property real goalY: wantedY < edge ? Theme.frame : wantedY + goalHeight > slide.height - edge ? slide.height - Theme.frame - goalHeight : wantedY
                    // The edges move on their own: the popout stretches on the way and settles
                    property real head: goalY
                    property real foot: goalY + goalHeight
                    readonly property bool atTop: y < edge
                    readonly property bool atBottom: y + height > slide.height - edge

                    x: win.side
                    width: win.open ? win.page.implicitWidth : 0
                    y: head
                    height: Math.max(0, foot - head)
                    clip: true

                    Behavior on head { enabled: win.animate; Glide { duration: win.duration * (1 + 0.3 * win.heading) } }
                    Behavior on foot { enabled: win.animate; Glide { duration: win.duration * (1 - 0.3 * win.heading) } }
                    Behavior on width {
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

                    readonly property var pages: ({
                        clock: clockPopout, dash: dashPopout, media: mediaPopout, audio: audioPopout, network: networkPopout, battery: batteryPopout,
                        cpu: cpuPopout, memory: memoryPopout, panel: panelPopout, tip: tipPopout, tray: trayPopout
                    })
                    PopoutPage { id: pageA; bar: win; pages: pop.pages }
                    PopoutPage { id: pageB; bar: win; pages: pop.pages }

                    Component { id: dashPopout; DashPopout { bar: win } }
                    Component { id: clockPopout; ClockPopout { bar: win } }
                    Component { id: mediaPopout; Item { implicitWidth: 332; implicitHeight: 196; Media { anchors.fill: parent; anchors.margins: 12; active: true } } }
                    Component { id: audioPopout; AudioPopout { bar: win } }
                    Component { id: networkPopout; NetworkPopout { bar: win } }
                    Component { id: batteryPopout; BatteryPopout {} }
                    Component { id: cpuPopout; CpuPopout {} }
                    Component { id: memoryPopout; MemoryPopout {} }
                    Component { id: panelPopout; PanelPopout { bar: win } }
                    Component { id: trayPopout; TrayPopout { bar: win; menu: win.trayItem?.trayItem?.menu ?? null } }
                    Component {
                        id: tipPopout
                        Item {
                            implicitWidth: tipLabel.implicitWidth + 32
                            implicitHeight: tipLabel.implicitHeight + 20
                            Label { id: tipLabel; anchors.centerIn: parent; text: win.tipItem?.tip ?? ""; color: Theme.textDim; lineHeight: 1.2 }
                        }
                    }
                }

                // ---- bar ----
                Item {
                    id: strip
                    // Fully outside once only the frame is left
                    x: -width * (1 - (win.side - Theme.frame) / (Theme.barWidth - Theme.frame))
                    y: 14
                    width: Theme.barWidth
                    height: parent.height - 28

                    BarItem {
                        id: clockItem
                        bar: win
                        popout: "clock" // on hover; a click opens the big panel
                        pinOnClick: false
                        onClicked: win.pin(this, "dash")
                        implicitHeight: clockColumn.implicitHeight + 12
                        SystemClock { id: clock; precision: SystemClock.Minutes }
                        Column {
                            id: clockColumn
                            anchors.centerIn: parent
                            Label { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(clock.date, "HH"); font.pixelSize: 18; font.weight: Font.Bold; lineHeight: 0.9 }
                            Label { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(clock.date, "mm"); font.pixelSize: 18; font.weight: Font.Bold; color: Theme.primary; lineHeight: 0.9 }
                            Label { anchors.horizontalCenter: parent.horizontalCenter; topPadding: 3; text: Qt.formatDate(clock.date, "d MMM"); font.pixelSize: 9; color: Theme.outline }
                        }
                    }

                    Workspaces { id: workspaces; x: 6; y: clockItem.height + 8; screen: win.screen }

                    // Window title, along the bar in the space that is left
                    Item {
                        id: titleSlot
                        readonly property real room: status.y - y - 16
                        y: workspaces.y + workspaces.height + 14
                        width: parent.width
                        height: title.width
                        visible: room > 70

                        Title {
                            id: title
                            // The other monitor keeps showing the window it had focused last
                            property HyprlandToplevel last: null
                            readonly property HyprlandWorkspace workspace: Hyprland.monitorFor(win.screen)?.activeWorkspace ?? null
                            readonly property HyprlandToplevel active: Hyprland.activeToplevel?.workspace === workspace ? Hyprland.activeToplevel : null
                            onActiveChanged: if (active) last = active
                            anchors.centerIn: parent
                            rotation: 90
                            width: Math.min(implicitWidth, 300, titleSlot.room)
                            source: last?.workspace === workspace ? last : workspace
                            text: last && last.workspace === workspace ? last.title : workspace?.toplevels.values.length ? workspace.lastIpcObject.lastwindowtitle ?? "" : ""
                        }
                    }

                    Column {
                        id: status
                        anchors.bottom: parent.bottom
                        spacing: 2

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
                                    x: parent.width - 16
                                    y: 4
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
                        // Tray, folded behind an arrow
                        Repeater {
                            model: SystemTray.items
                            BarItem {
                                id: trayEntry
                                required property SystemTrayItem modelData
                                readonly property SystemTrayItem trayItem: modelData
                                bar: win
                                tip: modelData.tooltipTitle || modelData.title || modelData.id
                                visible: implicitHeight > 0
                                implicitHeight: win.trayOpen ? 28 : 0
                                opacity: win.trayOpen ? 1 : 0
                                Behavior on implicitHeight { Glide { duration: Theme.glideFast } }
                                Behavior on opacity { Fade {} }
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
                        BarItem {
                            bar: win
                            visible: SystemTray.items.values.length > 0
                            icon: win.trayOpen ? "󰅀" : "󰅃"
                            tip: win.trayOpen ? "Hide tray" : "Tray: " + SystemTray.items.values.map(i => i.tooltipTitle || i.title || i.id).join(", ")
                            onClicked: win.trayOpen = !win.trayOpen
                        }
                        BarItem {
                            bar: win
                            visible: Sys.caps
                            icon: "󰪛"
                            iconColor: Theme.warning
                            tip: "Caps Lock is on"
                        }
                        BarItem {
                            readonly property MprisPlayer player: Players.current
                            bar: win
                            popout: "media"
                            pinOnClick: false
                            visible: player !== null
                            icon: Players.playing ? "󰝚" : "󰏤"
                            iconColor: Players.playing ? Theme.primary : Theme.outline
                            onClicked: event => event.button === Qt.LeftButton ? player.togglePlaying() : win.pin(this, "media")
                            onScrolled: d => d > 0 ? player.previous() : player.next()
                        }
                        BarItem {
                            bar: win
                            popout: "cpu"
                            icon: "󰻠"
                            text: Math.round(Sys.cpu * 100) + "%"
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
                            upright: true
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
                            onScrolled: d => Quickshell.execDetached([Sys.scripts + "/brightness.sh", d > 0 ? "up" : "down"])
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
                            width: Theme.barWidth
                            height: 9
                            readonly property string popout: ""
                            Rectangle { anchors.centerIn: parent; width: 18; height: 1; color: Theme.border }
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
                    }
                }
            }
        }
    }
}
