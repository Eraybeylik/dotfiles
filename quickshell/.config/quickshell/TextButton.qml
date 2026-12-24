import QtQuick

Rectangle {
    id: root

    property alias text: label.text
    property bool selected: false
    signal clicked

    implicitWidth: label.implicitWidth + 24
    implicitHeight: 34
    radius: 10
    color: selected ? Theme.primary : mouse.containsMouse ? Theme.hover : Theme.card
    Behavior on color { ColorFade { duration: Theme.fadeFast } }

    Ripple { area: mouse; radius: root.radius; color: label.color }
    Label {
        id: label
        anchors.centerIn: parent
        width: Math.min(implicitWidth, root.width - 16)
        elide: Text.ElideRight
        color: root.selected ? Theme.onPrimary : Theme.textDim
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
