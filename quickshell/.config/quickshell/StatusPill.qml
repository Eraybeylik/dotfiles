import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

// State of the computer. Every entry has its own page; the entries stay visible above it.
Pill {
    id: root

    side: "right"
    keep: true
    pageTop: 24

    // Only there while a program films or records
    Repeater {
        model: [
            { name: "Camera", icon: "󰄀", users: Privacy.camera },
            { name: "Screen", icon: "󰍹", users: Privacy.screen }
        ].filter(p => p.users.length)
        BarItem {
            required property var modelData
            bar: root.bar
            icon: modelData.icon
            iconColor: Theme.error
            alert: true
            tip: modelData.name + " in use: " + modelData.users.join(", ")
        }
    }
    BarItem {
        bar: root.bar
        visible: Sys.caps
        icon: "󰪛"
        iconColor: Theme.warning
        tip: "Caps Lock is on"
    }
    BarItem {
        bar: root.bar
        visible: Sys.updates > 0
        icon: "󰅢"
        iconColor: Theme.tertiary
        textColor: Theme.tertiary
        text: Sys.updates
        tip: Sys.updateList
        onClicked: Quickshell.execDetached(["kitty", "--title", "PacUpdate", "sh", "-c", "sleep 0.1; yay -Syu; echo; echo Done - press enter to exit; read _; qs ipc call status updates"])
    }
    BarItem {
        bar: root.bar
        visible: Sys.vpn !== null
        icon: "󰖂"
        iconColor: Theme.tertiary
        textColor: Theme.tertiary
        text: Sys.vpn?.ip ?? ""
        tip: (Sys.vpn?.name ?? "") + "  click to copy"
        onClicked: Quickshell.execDetached(["sh", "-c", 'printf %s "$1" | wl-copy && notify-send -t 2000 "VPN IP copied" "$1"', "sh", text])
    }
    // Modes, only while they are on; the quick settings behind the bell turn them on
    BarItem {
        bar: root.bar
        visible: Sys.nightLight
        icon: "󰖔"
        iconColor: Theme.primary
        tip: "Night light is on, click to turn it off"
        onClicked: Quickshell.execDetached([Sys.scripts + "/screen-filter.sh", "warm"])
    }
    BarItem {
        bar: root.bar
        visible: Sys.ebook
        icon: "󰂵"
        iconColor: Theme.primary
        tip: "E-book mode is on, click to turn it off"
        onClicked: Quickshell.execDetached([Sys.scripts + "/screen-filter.sh", "grayscale"])
    }
    BarItem {
        bar: root.bar
        visible: Sys.caffeine
        icon: "󰅶"
        iconColor: Theme.primary
        tip: "Caffeine on " + Sys.caffeineTime + ", click to turn it off"
        onClicked: Quickshell.execDetached([Sys.scripts + "/caffeine.sh", "toggle"])
    }
    BarItem {
        bar: root.bar
        popout: "cpu"
        icon: "󰻠"
        text: Math.round(Sys.cpu * 100) + "%"
    }
    BarItem {
        bar: root.bar
        popout: "memory"
        icon: "󰍛"
        text: Sys.memUsed.toFixed(1) + "G"
    }
    BarItem {
        readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired && d.connected)
        readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi)?.networks.values.find(n => n.connected)
        bar: root.bar
        popout: "network"
        icon: wired ? "󰈀" : wifi ? ["󰤟", "󰤢", "󰤥", "󰤨"][Math.min(3, Math.floor(wifi.signalStrength * 4))] : "󰖪"
        iconColor: wired || wifi ? Theme.outline : Theme.error
    }
    BarItem {
        readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
        bar: root.bar
        popout: "bluetooth"
        visible: adapter !== null
        icon: !adapter?.enabled ? "󰂲" : Bluetooth.devices.values.some(d => d.connected) ? "󰂱" : "󰂯"
        iconColor: icon === "󰂱" ? Theme.primary : Theme.outline
        onClicked: event => { if (event.button === Qt.RightButton) adapter.enabled = !adapter.enabled; }
    }
    BarItem {
        readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
        readonly property real level: audio?.volume ?? 0
        bar: root.bar
        popout: "audio"
        icon: audio?.muted ? "󰝟" : level < 0.34 ? "󰕿" : level < 0.67 ? "󰖀" : "󰕾"
        text: audio?.muted ? "off" : Math.round(level * 100) + "%"
        onClicked: event => { if (event.button === Qt.RightButton) audio.muted = !audio.muted; }
        onScrolled: d => audio.volume = Math.max(0, Math.min(1, level + d * 0.05))
    }
    BarItem {
        readonly property var mic: Pipewire.defaultAudioSource?.audio ?? null
        readonly property bool muted: mic?.muted ?? false
        readonly property bool used: Privacy.microphone.length > 0
        bar: root.bar
        visible: mic !== null
        icon: muted ? "󰍭" : "󰍬"
        iconColor: used && !muted ? Theme.error : Theme.outline
        alert: used && !muted
        tip: (used ? "Microphone " + (muted ? "muted, open in: " : "in use: ") + Privacy.microphone.join(", ") : "Microphone " + (muted ? "muted" : "on")) + "\nClick to " + (muted ? "unmute" : "mute")
        onClicked: mic.muted = !mic.muted
    }
    BarItem {
        readonly property var battery: UPower.displayDevice
        readonly property real level: battery.percentage
        bar: root.bar
        popout: "battery"
        visible: battery.isLaptopBattery
        icon: !UPower.onBattery ? "󰂄" : ["󰁺", "󰁼", "󰁾", "󰂀", "󰁹"][Math.min(4, Math.floor(level * 5))]
        iconColor: !UPower.onBattery ? Theme.primary : level <= 0.15 ? Theme.error : level <= 0.3 ? Theme.warning : Theme.outline
        textColor: UPower.onBattery && level <= 0.15 ? Theme.error : UPower.onBattery && level <= 0.3 ? Theme.warning : Theme.text
        text: Math.round(level * 100) + "%"
        onScrolled: d => Quickshell.execDetached([Sys.scripts + "/brightness.sh", d > 0 ? "up" : "down"])
    }
}
