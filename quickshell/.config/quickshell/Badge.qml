import QtQuick

// Small filled number next to an icon
Rectangle {
    id: root
    property int count: 0
    property bool dim: false
    anchors.verticalCenter: parent?.verticalCenter
    visible: count > 0
    width: Math.max(18, label.implicitWidth + 10)
    height: 18
    radius: 9
    color: dim ? Theme.track : Theme.primary
    Label { id: label; anchors.centerIn: parent; text: root.count; font.pixelSize: 11; font.weight: Font.Bold; color: root.dim ? Theme.text : Theme.onPrimary }
}
