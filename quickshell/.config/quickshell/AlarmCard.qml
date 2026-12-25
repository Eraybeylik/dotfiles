import QtQuick
import QtQuick.Layouts

// A timer that has run out, at the clock. Stays until it is answered.
PillCard {
    id: root

    property var timer: null // kept while the card shrinks
    readonly property var first: Timers.ringing[0] ?? null
    onFirstChanged: if (first) timer = first

    pill: "clock"
    wanted: first !== null
    fullWidth: 320
    fullHeight: 104

    RowLayout {
        x: 16
        y: 14
        width: parent.width - 32
        spacing: 12
        Label { text: "󰔛"; font.pixelSize: 26; color: Theme.primary }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Label { Layout.fillWidth: true; text: root.timer?.label ?? ""; textFormat: Text.PlainText; elide: Text.ElideRight; font.pixelSize: 14; font.weight: Font.Bold }
            Label { text: "Time is up  " + Timers.clock(root.timer?.end ?? 0); font.pixelSize: 11; color: Theme.textDim }
        }
    }
    RowLayout {
        x: 14
        y: 60
        width: parent.width - 28
        spacing: 8
        TextButton { Layout.fillWidth: true; Layout.preferredWidth: 1; text: "5 more minutes"; onClicked: Timers.snooze(root.first) }
        TextButton { Layout.fillWidth: true; Layout.preferredWidth: 1; text: "Done"; selected: true; onClicked: Timers.done(root.first) }
    }
}
