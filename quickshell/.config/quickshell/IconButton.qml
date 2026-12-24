import QtQuick

Rectangle {
    id: root

    property alias icon: label.text
    property alias iconSize: label.font.pixelSize
    property bool filled: false
    signal clicked

    implicitWidth: 34
    implicitHeight: 34
    radius: 10
    opacity: enabled ? 1 : 0.35
    color: filled ? Theme.primary : mouse.containsMouse ? Theme.hover : "transparent"
    scale: mouse.pressed ? 0.9 : 1

    Behavior on color { ColorFade { duration: Theme.fadeFast } }
    Behavior on scale { Move { duration: Theme.moveFast } }

    Ripple { area: mouse; radius: root.radius; color: label.color }
    Label {
        id: label
        anchors.centerIn: parent
        font.pixelSize: 18
        color: root.filled ? Theme.onPrimary : Theme.text
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
