import QtQuick
import QtQuick.Layouts
import qs

// One connection in a list. While `open`, `drawer` shows below it.
Item {
    id: root

    property string icon
    property string name
    property string detail
    property string status
    property bool active: false
    property bool selected: false
    property bool open: false
    property Component drawer
    signal chosen
    signal hovered(point at) // in the window

    implicitHeight: 54 + (open && content.item ? content.item.implicitHeight + 14 : 0)
    clip: true
    Behavior on implicitHeight { Glide {} }

    MouseArea {
        id: mouse
        width: parent.width
        height: 54
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: event => root.hovered(mapToItem(null, event.x, event.y))
        onClicked: root.chosen()
    }
    Item {
        width: parent.width
        height: 54
        Ripple { area: mouse; anchors.margins: 2; radius: 14; color: Theme.primary }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: root.selected ? 16 : 10
            anchors.rightMargin: 16
            spacing: 12
            Behavior on anchors.leftMargin { Move { duration: Theme.moveFast } }

            Rectangle {
                implicitWidth: 36
                implicitHeight: 36
                radius: 10
                color: root.active ? Theme.primary : Theme.track
                Behavior on color { ColorFade {} }
                Label { anchors.centerIn: parent; text: root.icon; font.pixelSize: 18; color: root.active ? Theme.onPrimary : Theme.text }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Label { Layout.fillWidth: true; text: root.name; textFormat: Text.PlainText; elide: Text.ElideRight; font.weight: root.selected ? Font.Bold : Font.Medium }
                Label { Layout.fillWidth: true; text: root.detail; textFormat: Text.PlainText; elide: Text.ElideRight; font.pixelSize: 11; color: root.selected ? Theme.textDim : Theme.outline }
            }
            Label { text: root.status; font.pixelSize: 12; color: root.active ? Theme.primary : Theme.outline }
        }
    }
    Loader {
        id: content
        x: 14
        y: 54
        width: parent.width - 28
        active: root.open || root.height > 55 // until it is folded again
        sourceComponent: root.drawer
        opacity: root.open ? 1 : 0
        Behavior on opacity { Fade {} }
    }
}
