import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets

// Now playing, from any MPRIS player (YouTube Music in Chrome, mpv, ...).
Rectangle {
    id: root

    property bool active: false // panel on screen: only then poll and animate

    readonly property var usable: Mpris.players.values.filter(p => p.trackTitle)
    readonly property MprisPlayer player: usable.find(p => p.isPlaying) ?? usable[0] ?? null
    readonly property bool playing: player?.isPlaying ?? false
    readonly property real length: player?.lengthSupported ? player.length : 0

    // Drop YouTube noise like "(Official Video)", "[Lyrics]", "(4K)"
    function clean(title: string): string {
        return title.replace(/\s*[(\[][^)\]]*(official|video|audio|lyric|clip|visuali[sz]er|hd|4k|mv)[^)\]]*[)\]]/gi, "").trim();
    }
    function time(s: real): string {
        const t = Math.max(0, Math.floor(s));
        const h = Math.floor(t / 3600), m = Math.floor(t / 60) % 60, sec = String(t % 60).padStart(2, "0");
        return h ? `${h}:${String(m).padStart(2, "0")}:${sec}` : `${m}:${sec}`;
    }

    radius: 10
    color: Theme.card

    // MPRIS does not push the position; ask while the panel is open
    Timer {
        running: root.active && root.playing
        triggeredOnStart: true
        interval: 500
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    Column {
        anchors.centerIn: parent
        visible: !root.player
        spacing: 6
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: "󰝛"; font.pixelSize: 30; color: Theme.outline }
        Label { text: "Nothing playing"; color: Theme.outline }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        visible: root.player
        spacing: 8

        RowLayout {
            spacing: 12

            ClippingRectangle {
                implicitWidth: 72
                implicitHeight: 72
                radius: 10
                color: Theme.hover

                Label { anchors.centerIn: parent; text: "󰝚"; font.pixelSize: 26; color: Theme.outline }
                Image {
                    anchors.fill: parent
                    source: root.player?.trackArtUrl ?? ""
                    sourceSize: Qt.size(256, 256)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    opacity: status === Image.Ready ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 250 } }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                Label {
                    Layout.fillWidth: true
                    text: root.clean(root.player?.trackTitle ?? "")
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                }
                Label {
                    Layout.fillWidth: true
                    text: root.player?.trackArtist ?? ""
                    color: Theme.textDim
                    elide: Text.ElideRight
                }
            }
        }

        WaveBar {
            Layout.fillWidth: true
            visible: root.length > 0
            value: root.length > 0 ? Math.min(1, root.player.position / root.length) : 0
            moving: root.active && root.playing
            interactive: root.player?.canSeek ?? false
            onSeek: v => root.player.position = v * root.length
        }

        RowLayout {
            Label { Layout.preferredWidth: 58; text: root.length > 0 ? root.time(root.player.position) : ""; font.pixelSize: 11; color: Theme.outline }
            Item { Layout.fillWidth: true }
            IconButton { icon: "󰒮"; enabled: root.player?.canGoPrevious ?? false; onClicked: root.player.previous() }
            IconButton { icon: root.playing ? "󰏤" : "󰐊"; filled: true; enabled: root.player?.canTogglePlaying ?? false; onClicked: root.player.togglePlaying() }
            IconButton { icon: "󰒭"; enabled: root.player?.canGoNext ?? false; onClicked: root.player.next() }
            Item { Layout.fillWidth: true }
            Label { Layout.preferredWidth: 58; horizontalAlignment: Text.AlignRight; text: root.length > 0 ? root.time(root.length) : ""; font.pixelSize: 11; color: Theme.outline }
        }
    }
}
