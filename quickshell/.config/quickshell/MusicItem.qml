import QtQuick
import Quickshell.Services.Mpris

// Music in the bar: dancing bars, the running title and a button. While it is paused only
// the button stays, so the window title gets the room.
BarItem {
    id: root

    property real room: 200 // for the title at most
    readonly property MprisPlayer player: Players.current
    readonly property string song: player ? [Players.clean(player.trackTitle), player.trackArtist].filter(t => t).join(" - ") : ""

    popout: "media"
    pinOnClick: false
    onClicked: event => event.button === Qt.LeftButton ? player?.togglePlaying() : bar.pin(this, "media")
    onScrolled: d => d > 0 ? player?.previous() : player?.next()

    Row {
        anchors.verticalCenter: parent?.verticalCenter
        visible: Players.playing
        height: 16
        spacing: 2
        Repeater {
            model: 5
            Rectangle {
                required property int index
                anchors.verticalCenter: parent.verticalCenter
                width: 3
                height: Math.max(3, 16 * Beat.levels[index] / 100)
                radius: 1.5
                color: Theme.primary
            }
        }
    }
    // Runs once around, rests, runs again. It moves together with the bars, so both cost one repaint
    Item {
        id: slot
        readonly property bool long: text.implicitWidth > width
        property int step: 0
        readonly property int rest: 60 // ticks, 4 s
        readonly property real shift: Math.min(text.implicitWidth + 40, Math.max(0, step - rest) * 2)
        anchors.verticalCenter: parent?.verticalCenter
        visible: Players.playing
        width: Math.min(text.implicitWidth, root.room)
        height: text.implicitHeight
        clip: true
        Connections {
            target: Beat
            enabled: slot.long
            function onTick(): void { slot.step = slot.shift < text.implicitWidth + 40 ? slot.step + 1 : 0; }
        }
        Label {
            id: text
            x: -slot.shift
            text: root.song
            textFormat: Text.PlainText
            font.pixelSize: 12
            color: Theme.textDim
            onTextChanged: slot.step = 0
        }
        Label { x: text.x + text.implicitWidth + 40; visible: slot.long; text: root.song; textFormat: Text.PlainText; font: text.font; color: text.color }
    }
    Rectangle {
        anchors.verticalCenter: parent?.verticalCenter
        width: 22
        height: 22
        radius: 11
        color: Players.playing ? Theme.primary : Theme.track
        Label { anchors.centerIn: parent; text: Players.playing ? "󰏤" : "󰐊"; font.pixelSize: 13; color: Players.playing ? Theme.onPrimary : Theme.text }
    }
}
