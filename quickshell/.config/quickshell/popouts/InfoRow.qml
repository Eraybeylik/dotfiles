import QtQuick
import QtQuick.Layouts
import qs

RowLayout {
    property alias label: name.text
    property alias value: data.text
    property alias valueColor: data.color
    Label { id: name; color: Theme.outline; Layout.fillWidth: true }
    Label { id: data }
}
