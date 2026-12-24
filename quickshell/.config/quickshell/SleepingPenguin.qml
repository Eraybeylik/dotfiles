import QtQuick

// For an empty notification list.
Column {
    id: root
    spacing: 8

    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 72
        height: 84
        PixelArt {
            y: 24
            source: Qt.resolvedUrl("sprites/penguin.png")
            cell: Qt.size(12, 12)
            factor: 5
            frame: 3
        }
        // One z after another drifts up
        Repeater {
            model: 2
            Label {
                id: z
                required property int index
                property real rise: 0
                text: "z"
                x: 56 + rise * 14
                y: 28 - rise * 28
                font.pixelSize: 11 + rise * 7
                color: Theme.primary
                opacity: Math.sin(rise * Math.PI) * 0.9
                SequentialAnimation {
                    running: root.visible
                    PauseAnimation { duration: z.index * 1500 }
                    NumberAnimation { target: z; property: "rise"; from: 0; to: 1; duration: 3000; loops: Animation.Infinite }
                }
            }
        }
    }
    Label { anchors.horizontalCenter: parent.horizontalCenter; text: "All caught up"; color: Theme.outline }
}
