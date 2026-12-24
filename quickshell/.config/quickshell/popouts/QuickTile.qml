import QtQuick
import QtQuick.Layouts
import qs

// On/off tile. `expandable` adds an arrow that opens a list.
Rectangle {
    id: root

    property string icon
    property string label
    property string detail
    property bool active: false
    property bool expandable: false
    signal toggled
    signal expanded

    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: 48
    radius: 12
    color: active ? Qt.alpha(Theme.primary, mouse.containsMouse ? 0.28 : 0.2) : mouse.containsMouse ? Theme.hover : Theme.card
    Behavior on color { ColorFade {} }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
    Ripple { area: mouse; radius: root.radius; color: root.active ? Theme.primary : Theme.text }
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: root.expandable ? 4 : 12
        spacing: 10
        Label { text: root.icon; font.pixelSize: 18; color: root.active ? Theme.primary : Theme.outline }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Label { Layout.fillWidth: true; text: root.label; elide: Text.ElideRight }
            Label { Layout.fillWidth: true; visible: text; text: root.detail; elide: Text.ElideRight; font.pixelSize: 11; color: Theme.outline; textFormat: Text.PlainText }
        }
        IconButton { visible: root.expandable; implicitWidth: 28; icon: "󰅂"; onClicked: root.expanded() }
    }
}
