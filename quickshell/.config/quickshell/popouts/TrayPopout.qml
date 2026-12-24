import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs

// Right-click menu of a tray icon, drawn in our style. Submenus open in place.
Item {
    id: root
    required property var bar
    property var menu: null
    property var path: [] // opened submenus

    onMenuChanged: path = []
    implicitWidth: Math.max(200, column.implicitWidth + 16)
    implicitHeight: column.implicitHeight + 16

    QsMenuOpener {
        id: opener
        menu: root.path.length ? root.path[root.path.length - 1] : root.menu
    }

    component Entry: Rectangle {
        id: entry
        property string label
        property string glyph
        property string image
        property bool active: true
        signal chosen
        Layout.fillWidth: true
        implicitWidth: line.implicitWidth + 24
        implicitHeight: 32
        radius: 8
        color: mouse.containsMouse && active ? Theme.hover : "transparent"
        Ripple { area: mouse; radius: 8 }
        RowLayout {
            id: line
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 10
            IconImage { visible: entry.image; source: entry.image; implicitSize: 16 }
            Label { visible: text; text: entry.glyph; color: Theme.primary }
            Label { Layout.fillWidth: true; Layout.maximumWidth: 320; elide: Text.ElideRight; text: entry.label; color: entry.active ? Theme.text : Theme.outline }
        }
        MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; enabled: entry.active; onClicked: entry.chosen() }
    }

    ColumnLayout {
        id: column
        x: 8
        y: 8
        width: parent.width - 16
        spacing: 2

        Entry {
            visible: root.path.length > 0
            glyph: "󰅁"
            label: "Back"
            onChosen: root.path = root.path.slice(0, -1)
        }
        Repeater {
            model: opener.children
            Loader {
                id: slot
                required property var modelData
                Layout.fillWidth: true
                sourceComponent: modelData.isSeparator ? line : entryComponent
                Component {
                    id: line
                    Item { implicitHeight: 9; Rectangle { anchors.centerIn: parent; width: parent.width - 16; height: 1; color: Theme.border } }
                }
                Component {
                    id: entryComponent
                    Entry {
                        label: slot.modelData.text.replace(/_(?=\S)/, "")
                        glyph: slot.modelData.hasChildren ? "󰅂" : slot.modelData.checkState === Qt.Checked ? "󰄬" : ""
                        image: slot.modelData.icon
                        active: slot.modelData.enabled
                        onChosen: {
                            if (slot.modelData.hasChildren) {
                                root.path = [...root.path, slot.modelData];
                                return;
                            }
                            slot.modelData.triggered();
                            root.bar.dismiss();
                        }
                    }
                }
            }
        }
    }
}
