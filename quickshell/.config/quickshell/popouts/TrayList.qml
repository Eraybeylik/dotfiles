import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs

// Programs in the tray. A right click opens the menu of a program.
Item {
    id: root
    required property var bar

    implicitWidth: 280
    implicitHeight: column.implicitHeight + 24

    ColumnLayout {
        id: column
        x: 12
        y: 12
        width: parent.width - 24
        spacing: 2

        Label { Layout.leftMargin: 10; Layout.bottomMargin: 6; text: "Tray"; font.weight: Font.Bold }
        Repeater {
            model: SystemTray.items
            Rectangle {
                id: row
                required property SystemTrayItem modelData
                Layout.fillWidth: true
                implicitHeight: 36
                radius: 10
                color: mouse.containsMouse ? Theme.hover : "transparent"
                Ripple { area: mouse }
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 10
                    IconImage { implicitSize: 18; source: row.modelData.icon }
                    Label { Layout.fillWidth: true; elide: Text.ElideRight; textFormat: Text.PlainText; text: row.modelData.tooltipTitle || row.modelData.title || row.modelData.id }
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: event => {
                        const item = row.modelData;
                        if (event.button === Qt.MiddleButton) {
                            item.secondaryActivate();
                        } else if (item.hasMenu && (event.button === Qt.RightButton || item.onlyMenu)) {
                            root.bar.trayItem = item;
                            root.bar.pin(root.bar.item, "tray");
                        } else {
                            item.activate();
                            root.bar.dismiss();
                        }
                    }
                }
            }
        }
    }
}
