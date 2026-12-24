import QtQuick

// One entry of the bar. Hovering opens `popout` (or shows `tip`), clicking pins it
// unless the entry handles the click itself.
Item {
    id: root

    required property var bar
    property string popout: ""
    property string tip: ""
    property string icon: ""
    property string text: ""
    property color iconColor: Theme.outline
    property color textColor: Theme.text
    property bool pinOnClick: popout !== ""
    property int minTextWidth: 0
    property real maxTextWidth: 10000
    signal clicked(var event)
    signal scrolled(int direction)

    implicitWidth: row.implicitWidth + 20
    implicitHeight: 36

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 5
        anchors.bottomMargin: 5
        radius: 8
        color: mouse.containsMouse || (root.bar.open && root.bar.item === root) ? Theme.hover : "transparent"
        Behavior on color { ColorFade { duration: Theme.fadeFast } }
        Ripple { area: mouse; radius: 8 }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 7
        Label {
            anchors.verticalCenter: parent.verticalCenter
            visible: text
            text: root.icon
            font.pixelSize: 14
            color: root.iconColor
            Behavior on color { ColorFade {} }
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            visible: text
            width: Math.min(root.maxTextWidth, Math.max(implicitWidth, root.minTextWidth))
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: root.text
            color: root.textColor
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
        onClicked: event => {
            if (root.pinOnClick && event.button === Qt.LeftButton)
                root.bar.pin(root, root.popout);
            root.clicked(event);
        }
        onWheel: event => {
            turned += event.angleDelta.y;
            if (Math.abs(turned) < 120)
                return;
            root.scrolled(turned > 0 ? 1 : -1);
            turned = 0;
        }
    }
}
