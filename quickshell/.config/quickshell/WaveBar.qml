import QtQuick

// Progress bar whose played part is a moving wave; flattens when paused.
Item {
    id: root

    property real value: 0
    property bool moving: false
    property bool interactive: false
    signal seek(real v)

    property real phase: 0
    property real amplitude: moving ? 3 : 0
    Behavior on amplitude { NumberAnimation { duration: 300 } }

    implicitHeight: 16
    onValueChanged: canvas.requestPaint()
    onAmplitudeChanged: canvas.requestPaint()

    // 30 fps is enough for the wave and keeps the CPU idle
    Timer {
        running: root.moving
        interval: 33
        repeat: true
        onTriggered: { root.phase += 0.16; canvas.requestPaint(); }
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d"), mid = height / 2, x = 2 + (width - 4) * root.value;
            ctx.reset();
            ctx.lineWidth = 3;
            ctx.lineCap = "round";
            if (x + 8 < width - 2) {
                ctx.strokeStyle = Theme.border;
                ctx.beginPath();
                ctx.moveTo(x + 8, mid);
                ctx.lineTo(width - 2, mid);
                ctx.stroke();
            }
            ctx.strokeStyle = Theme.primary;
            ctx.beginPath();
            for (let i = 2; i <= x; i += 2)
                ctx.lineTo(i, mid + root.amplitude * Math.sin(i / 5 - root.phase));
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(x, mid - 5);
            ctx.lineTo(x, mid + 5);
            ctx.stroke();
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.interactive
        cursorShape: Qt.PointingHandCursor
        onClicked: event => root.seek(Math.max(0, Math.min(1, event.x / width)))
    }
}
