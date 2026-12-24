import QtQuick

// Upright slider with its icon inside. Drag, click or wheel; clicking the icon is `toggled`.
Item {
    id: root

    property real value: 0
    property string icon: ""
    property bool dim: false
    readonly property alias pressed: mouse.pressed
    signal moved(real v)
    signal toggled

    implicitWidth: 44
    implicitHeight: 190

    Label {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.dim ? "off" : Math.round(root.value * 100)
        font.pixelSize: 11
        color: Theme.textDim
    }
    Rectangle {
        id: track
        y: 20
        width: parent.width
        height: parent.height - 20
        radius: 14
        color: Theme.track

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            // Never smaller than the icon standing on it
            height: width + (parent.height - width) * Math.max(0, Math.min(1, root.value))
            radius: 14
            color: root.dim ? Theme.outline : Theme.primary
            Behavior on height { enabled: !mouse.pressed; Glide { duration: Theme.glideFast } }
            Behavior on color { ColorFade {} }
        }
        Label {
            anchors { bottom: parent.bottom; bottomMargin: 12; horizontalCenter: parent.horizontalCenter }
            text: root.icon
            font.pixelSize: 19
            color: Theme.onPrimary
        }
        MouseArea {
            id: mouse
            property bool onIcon: false
            function send(y: real): void { root.moved(Math.max(0, Math.min(1, 1 - (y - width / 2) / (height - width)))); }
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onPressed: event => {
                onIcon = event.y > height - width;
                if (!onIcon)
                    send(event.y);
            }
            onPositionChanged: event => {
                if (onIcon && event.y > height - width)
                    return;
                onIcon = false;
                send(event.y);
            }
            onClicked: if (onIcon) root.toggled()
            onWheel: event => root.moved(Math.max(0, Math.min(1, root.value + (event.angleDelta.y > 0 ? 0.05 : -0.05))))
        }
    }
}
