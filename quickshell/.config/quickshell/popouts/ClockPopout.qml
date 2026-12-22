import QtQuick
import QtQuick.Layouts
import Quickshell
import qs

RowLayout {
    id: root
    required property var bar

    spacing: 0
    SystemClock { id: clock; precision: SystemClock.Minutes }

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
            active: true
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

        Calendar { today: clock.date }
        TextButton {
            Layout.fillWidth: true
            text: "󰃭  Google Calendar"
            onClicked: {
                Quickshell.execDetached([Sys.barScripts + "/calendar.sh"]);
                root.bar.dismiss();
            }
        }
    }
}
