import QtQuick

// Row of pages; the filled mark glides to the current one.
Rectangle {
    id: root

    required property var pages // { id, name, glyph }
    property string current: ""
    readonly property real part: (width - 8) / pages.length
    signal picked(string id)

    implicitHeight: 40
    radius: 13
    color: Theme.card

    Rectangle {
        x: 4 + root.part * root.pages.findIndex(p => p.id === root.current)
        y: 4
        width: root.part
        height: parent.height - 8
        radius: 10
        color: Theme.primary
        Behavior on x { Move { duration: Theme.moveFast } }
    }
    Row {
        x: 4
        height: parent.height
        Repeater {
            model: root.pages
            Item {
                id: tab
                required property var modelData
                readonly property bool chosen: modelData.id === root.current
                width: root.part
                height: root.height
                Ripple { area: tabMouse; anchors.margins: 4 }
                Row {
                    anchors.centerIn: parent
                    spacing: 7
                    Repeater {
                        model: [tab.modelData.glyph, tab.modelData.name]
                        Label {
                            required property string modelData
                            required property int index
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData
                            font.pixelSize: index ? 12 : 15
                            font.weight: tab.chosen ? Font.Bold : Font.Medium
                            color: tab.chosen ? Theme.onPrimary : tabMouse.containsMouse ? Theme.text : Theme.textDim
                            Behavior on color { ColorFade {} }
                        }
                    }
                }
                MouseArea { id: tabMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.picked(tab.modelData.id) }
            }
        }
    }
}
