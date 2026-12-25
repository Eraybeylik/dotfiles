import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

// One menu entry: a row or a tile (system).
Item {
    id: root

    required property var item
    property string kind: "row"
    property bool selected: false
    property real progress: 1 // entrance, 0..1

    property real shown: 1 // search results coming and going

    opacity: progress * shown * (item.hidden ? 0.5 : 1)
    transform: Translate { x: root.kind === "row" ? -24 * (1 - root.progress) : 0; y: root.kind === "row" ? 0 : 18 * (1 - root.progress) }

    component Face: Rectangle {
        id: face
        property real size: 36
        implicitWidth: size
        implicitHeight: size
        radius: size * 0.28
        color: root.item.swatch || (root.selected ? Theme.primary : Theme.track)
        Behavior on color { ColorFade {} }
        // Second half of a theme's colors
        Rectangle {
            visible: !!root.item.accent
            anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
            width: parent.width / 2
            topRightRadius: face.radius
            bottomRightRadius: face.radius
            color: root.item.accent ?? "transparent"
        }
        readonly property string path: root.item.icon ? Quickshell.iconPath(root.item.icon, true) : ""
        IconImage { anchors.centerIn: parent; implicitSize: face.size * 0.68; source: face.path; visible: face.path; asynchronous: true }
        Label {
            anchors.centerIn: parent
            visible: !face.path && !root.item.swatch
            text: root.item.glyph
            font.pixelSize: face.size * 0.52
            color: root.selected ? Theme.onPrimary : Theme.text
        }
    }

    // ---- row ----
    RowLayout {
        visible: root.kind === "row"
        anchors.fill: parent
        anchors.leftMargin: root.selected ? 16 : 10
        anchors.rightMargin: 14
        spacing: 12
        Behavior on anchors.leftMargin { Move { duration: Theme.moveFast } }

        Face { visible: !root.item.image }
        ClippingRectangle {
            visible: !!root.item.image
            implicitWidth: 64
            implicitHeight: 36
            radius: 8
            color: Theme.track
            Image { anchors.fill: parent; source: root.item.image ? "file://" + root.item.image : ""; sourceSize.width: 128; fillMode: Image.PreserveAspectCrop; asynchronous: true }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Label { Layout.fillWidth: true; text: root.item.name; textFormat: Text.PlainText; elide: Text.ElideRight; maximumLineCount: 1; font.weight: root.selected ? Font.Bold : Font.Medium }
            Label { Layout.fillWidth: true; visible: text; text: root.item.detail ?? ""; textFormat: Text.PlainText; elide: Text.ElideRight; maximumLineCount: 1; font.pixelSize: 11; color: root.selected ? Theme.textDim : Theme.outline }
        }
        Repeater {
            model: root.item.caps ?? []
            Rectangle {
                required property string modelData
                implicitWidth: Math.max(28, cap.implicitWidth + 16)
                implicitHeight: 26
                radius: 7
                color: Theme.track
                Rectangle { anchors.fill: parent; anchors.bottomMargin: 3; radius: 7; color: Theme.surface; border.width: 1; border.color: Theme.border }
                Label { id: cap; anchors.centerIn: parent; anchors.verticalCenterOffset: -1; text: parent.modelData; font.pixelSize: 11; color: root.selected ? Theme.primary : Theme.textDim }
            }
        }
        Label { visible: root.item.pinned ?? false; text: "󰐃"; font.pixelSize: 14; color: Theme.outline }
        Label { visible: root.item.checked ?? false; text: "󰄬"; font.pixelSize: 18; color: Theme.primary }
        Label { visible: root.selected && !root.item.caps; text: "󰌑"; font.pixelSize: 16; color: Theme.primary }
    }

    // ---- tile ----
    ColumnLayout {
        visible: root.kind === "tile"
        anchors.centerIn: parent
        spacing: 9
        Face { Layout.alignment: Qt.AlignHCenter; size: 46; scale: root.selected ? 1.08 : 1; Behavior on scale { Move { duration: Theme.moveFast } } }
        Label { Layout.alignment: Qt.AlignHCenter; text: root.item.name; font.pixelSize: 12; color: root.selected || root.item.on ? Theme.primary : Theme.textDim; font.weight: root.selected ? Font.Bold : Font.Medium }
    }
}
