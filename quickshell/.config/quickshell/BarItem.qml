import QtQuick

// One entry of the bar. Hovering opens `popout` (or shows `tip`), clicking pins it
// unless the entry handles the click itself.
Item {
    id: root

    required property var bar
    readonly property Pill pill: parent?.pill ?? null
    property string popout: ""
    property string tip: ""
    property string icon: ""
    property string text: ""
    property color iconColor: Theme.outline
    property color textColor: Theme.text
    property bool pinOnClick: popout !== ""
    property bool alert: false // red dot: something is listening or watching
    default property alias content: row.data
    signal clicked(var event)
    signal scrolled(int direction)

    implicitWidth: row.width + 14
    implicitHeight: Theme.barHeight

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 4
        anchors.bottomMargin: 4
        radius: height / 2
        color: mouse.containsMouse || (root.pill?.keep && root.bar.open && root.bar.item === root) ? Theme.hover : "transparent"
        Behavior on color { ColorFade { duration: Theme.fadeFast } }
        Ripple { area: mouse; radius: 13 }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6
        Label {
            anchors.verticalCenter: parent.verticalCenter
            visible: text
            text: root.icon
            font.pixelSize: 16
            color: root.iconColor
            Behavior on color { ColorFade {} }
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            visible: text
            textFormat: Text.PlainText
            text: root.text
            font.pixelSize: 12
            color: root.textColor
        }
    }

    Rectangle {
        x: parent.width - 11
        y: 7
        width: 6
        height: 6
        radius: 3
        color: Theme.error
        visible: root.alert
        SequentialAnimation on opacity {
            running: root.alert
            loops: 4 // draws the eye, then rests: an endless blink would keep the bar repainting
            NumberAnimation { to: 0.2; duration: 500 }
            NumberAnimation { to: 1; duration: 500 }
        }
    }

    MouseArea {
        id: mouse
        property real turned: 0
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onEntered: root.bar.enter(root)
        onExited: root.bar.exit(root)
        onClicked: event => root.clicked(event)
        onWheel: event => {
            turned += event.angleDelta.y;
            if (Math.abs(turned) < 120)
                return;
            root.scrolled(turned > 0 ? 1 : -1);
            turned = 0;
        }
    }
    onClicked: event => {
        if (pinOnClick && event.button === Qt.LeftButton)
            bar.pin(this, popout);
    }
}
