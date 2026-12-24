import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// The clock of the lock screen on the wallpaper, on workspaces without windows.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property ShellScreen modelData
        readonly property bool free: Hyprland.monitorFor(modelData)?.activeWorkspace?.toplevels.values.length === 0

        screen: modelData
        anchors { top: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: 760
        implicitHeight: 360
        color: "transparent"
        mask: Region {} // clicks go to the wallpaper
        WlrLayershell.namespace: "desktop-clock" // not "quickshell:", those get blur behind them
        WlrLayershell.layer: WlrLayer.Bottom

        SystemClock { id: clock; precision: SystemClock.Minutes }

        Column {
            anchors { right: parent.right; top: parent.top; rightMargin: 90; topMargin: 70 - (win.free ? 0 : 30) }
            opacity: win.free ? 1 : 0
            Behavior on opacity { Fade { duration: Theme.fadeSlow } }
            Behavior on anchors.topMargin { Move {} }
            layer.enabled: opacity > 0
            layer.effect: MultiEffect { shadowEnabled: true; shadowOpacity: 0.6; shadowBlur: 0.8; shadowVerticalOffset: 3 }

            Label { anchors.right: parent.right; text: Qt.formatTime(clock.date, "HH:mm"); font.pixelSize: 170; font.weight: Font.Bold }
            Label { anchors.right: parent.right; text: clock.date.toLocaleDateString(Qt.locale("en_US"), "dddd, d MMMM"); font.pixelSize: 24 }
        }
    }
}
