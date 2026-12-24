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
    property bool upright: false
    signal clicked(var event)
    signal scrolled(int direction)

    implicitWidth: Theme.barWidth
    implicitHeight: column.implicitHeight + 10

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: 5
        anchors.rightMargin: 5
        radius: 10
        color: mouse.containsMouse || (root.bar.open && root.bar.item === root) ? Theme.hover : "transparent"
        Behavior on color { ColorFade { duration: Theme.fadeFast } }
        Ripple { area: mouse; radius: 10 }
    }

    Column {
        id: column
        anchors.centerIn: parent
        spacing: 1
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: text
            text: root.icon
            font.pixelSize: 16
            color: root.iconColor
            Behavior on color { ColorFade {} }
        }
        // Long texts run along the bar
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.text
            implicitWidth: root.upright ? label.implicitHeight : label.implicitWidth
            implicitHeight: root.upright ? label.implicitWidth + 4 : label.implicitHeight
            Label {
                id: label
                anchors.centerIn: parent
                rotation: root.upright ? 90 : 0
                textFormat: Text.PlainText
                text: root.text
                font.pixelSize: root.upright ? 11 : 10
                color: root.textColor
            }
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
