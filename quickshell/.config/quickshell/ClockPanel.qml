import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

// Clock popup: time, now playing, calendar. Grows out of the bar's clock.
// Toggle: qs ipc call clock toggle
Scope {
    id: root

    property bool open: false
    property bool mounted: false // stays true until the closing animation ends
    property double closedAt: 0

    function show(): void {
        win.screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0];
        calendar.reset();
        mounted = true;
        open = true;
    }
    function hide(): void {
        if (!open)
            return;
        open = false;
        closedAt = Date.now();
    }

    IpcHandler {
        target: "clock"
        function toggle(): void {
            if (root.open)
                root.hide();
            // The click on the bar's clock already closed the panel through the
            // focus grab; do not open it again with the same click
            else if (Date.now() - root.closedAt > 300)
                root.show();
        }
    }

    // Kept loaded and only shown: building it on every click cost over 100 ms
    PanelWindow {
        id: win

        property real reveal: 0
        readonly property bool open: root.open

        function animate(): void {
            anim.stop();
            anim.to = open ? 1 : 0;
            anim.duration = open ? 480 : 200;
            anim.easing.bezierCurve = open ? Theme.curveOpen : Theme.curveClose;
            anim.start();
        }
        onOpenChanged: animate()

        visible: root.mounted
        anchors.top: true
        margins.top: 8
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: 0
        // Room for the overshoot of the opening curve
        implicitWidth: content.implicitWidth + 80
        implicitHeight: content.implicitHeight + 60
        color: "transparent"
        mask: Region { item: card }

        WlrLayershell.namespace: "quickshell:clock"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        HyprlandFocusGrab {
            windows: [win]
            active: root.open
            onCleared: root.hide()
        }

        NumberAnimation {
            id: anim
            target: win
            property: "reveal"
            easing.type: Easing.BezierSpline
            onFinished: if (!root.open) root.mounted = false
        }

        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }

        Rectangle {
            id: card

            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: 170 + (content.implicitWidth - 170) * win.reveal
            height: Math.max(0, content.implicitHeight * win.reveal)
            radius: Theme.radius
            color: Theme.glass
            border.color: Theme.border
            border.width: 1
            clip: true
            opacity: Math.min(1, win.reveal * 4)
            focus: true
            Keys.onEscapePressed: root.hide()

            RowLayout {
                id: content

                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                opacity: Math.max(0, Math.min(1, (win.reveal - 0.4) / 0.5))
                spacing: 0

                ColumnLayout {
                    Layout.margins: 16
                    Layout.preferredWidth: 300
                    spacing: 0

                    Label {
                        Layout.leftMargin: 4
                        text: Qt.formatTime(clock.date, "HH:mm")
                        font.pixelSize: 60
                        font.weight: Font.Bold
                    }
                    Label {
                        Layout.leftMargin: 6
                        text: Qt.formatDate(clock.date, "dddd, d MMMM")
                        font.pixelSize: 14
                        color: Theme.primary
                    }
                    Media {
                        active: root.mounted
                        Layout.topMargin: 16
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 164
                    }
                }

                Rectangle {
                    Layout.fillHeight: true
                    Layout.topMargin: 16
                    Layout.bottomMargin: 16
                    implicitWidth: 1
                    color: Theme.border
                }

                ColumnLayout {
                    Layout.margins: 16
                    spacing: 8

                    Calendar { id: calendar; today: clock.date }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 34
                        radius: 10
                        color: googleMouse.containsMouse ? Theme.hover : Theme.card
                        Behavior on color { ColorAnimation { duration: 150 } }

                        Label { anchors.centerIn: parent; text: "󰃭  Google Calendar"; color: Theme.textDim }
                        MouseArea {
                            id: googleMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Quickshell.execDetached([Quickshell.env("HOME") + "/.config/waybar/scripts/calendar.sh"]);
                                root.hide();
                            }
                        }
                    }
                }
            }
        }
    }
}
