pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

// Short messages about the machine itself. They leave after three seconds and are not
// kept in the notification list. Scripts reach it with a tagged notification, see Notifs.
Singleton {
    id: root

    property var list: [] // { key, icon, title, text, end }, the newest last

    // A new message with the same key takes the place of the old one
    function show(key: string, icon: string, title: string, text: string): void {
        list = [...list.filter(t => t.key !== key), { key, icon, title, text, end: Date.now() + 3000 }].slice(-4);
    }
    Timer {
        interval: 200
        repeat: true
        running: root.list.length > 0
        onTriggered: if (root.list.some(t => t.end <= Date.now())) root.list = root.list.filter(t => t.end > Date.now())
    }

    // Values that only arrive while the shell starts are no news
    property bool armed: false
    Timer { interval: 6000; running: true; onTriggered: root.armed = true }

    readonly property bool onBattery: UPower.onBattery
    onOnBatteryChanged: {
        if (!armed)
            return;
        const level = Math.round(UPower.displayDevice.percentage * 100) + "%";
        onBattery ? show("power", "󰁹", "On battery", level + " left") : show("power", "󰂄", "Charger connected", level);
    }

    readonly property bool caps: Sys.caps
    onCapsChanged: if (armed) show("caps", "󰪛", "Caps Lock", caps ? "On" : "Off")

    // The name of a tunnel that just closed is no longer known
    readonly property string vpn: Sys.vpn ? `${Sys.vpn.name}  ${Sys.vpn.ip}` : ""
    onVpnChanged: if (armed) show("vpn", vpn ? "󰦝" : "󰦞", vpn ? "VPN connected" : "VPN disconnected", vpn)

    // A headset shows up as a few quick changes: only the last one counts
    readonly property PwNode speaker: Pipewire.defaultAudioSink
    property string speakerName: ""
    onSpeakerChanged: settle.restart()
    Timer {
        id: settle
        interval: 600
        onTriggered: {
            const name = root.speaker?.description || root.speaker?.name || "";
            if (root.armed && name && name !== root.speakerName)
                root.show("speaker", "󰓃", "Sound output", name);
            root.speakerName = name || root.speakerName;
        }
    }
}
