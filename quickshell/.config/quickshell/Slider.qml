import QtQuick

Item {
    id: root

    property real value: 0
    property bool dim: false
    signal moved(real v)

    implicitHeight: 20

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: mouse.containsMouse || mouse.pressed ? 10 : 8
        radius: height / 2
        color: Theme.track
        Behavior on height { Glide { duration: Theme.glideFast } }

        Rectangle {
            width: Math.max(root.value > 0 ? height : 0, parent.width * Math.min(1, root.value))
            height: parent.height
            radius: height / 2
            color: root.dim ? Theme.outline : Theme.primary
        }
    }

    MouseArea {
        id: mouse
        function send(x: real): void { root.moved(Math.max(0, Math.min(1, x / width))); }
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: event => send(event.x)
        onPositionChanged: event => { if (pressed) send(event.x); }
        onWheel: event => root.moved(Math.max(0, Math.min(1, root.value + (event.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
