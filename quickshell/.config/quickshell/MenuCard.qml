import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

// One menu entry: a row, a tile (system) or a window with its live picture.
Item {
    id: root

    required property var item
    property string kind: "row"
    property bool selected: false
    property real progress: 1 // entrance, 0..1

    opacity: progress
    transform: Translate { x: root.kind === "row" ? -24 * (1 - root.progress) : 0; y: root.kind === "row" ? 0 : 18 * (1 - root.progress) }

    component Face: Rectangle {
        id: face
        property real size: 36
        implicitWidth: size
        implicitHeight: size
        radius: size * 0.28
        color: root.item.swatch || (root.selected ? Theme.primary : Theme.track)
        Behavior on color { ColorAnimation { duration: 180 } }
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
        Behavior on anchors.leftMargin { NumberAnimation { duration: 260; easing.type: Easing.OutBack } }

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
        Label { visible: root.selected && !root.item.caps; text: "󰌑"; font.pixelSize: 16; color: Theme.primary }
    }

    // ---- tile ----
    ColumnLayout {
        visible: root.kind === "tile"
        anchors.centerIn: parent
        spacing: 9
        Face { Layout.alignment: Qt.AlignHCenter; size: 46; scale: root.selected ? 1.08 : 1; Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutBack } } }
        Label { Layout.alignment: Qt.AlignHCenter; text: root.item.name; font.pixelSize: 12; color: root.selected || root.item.on ? Theme.primary : Theme.textDim; font.weight: root.selected ? Font.Bold : Font.Medium }
    }

    // ---- window ----
    Loader {
        active: root.kind === "window"
        anchors.fill: parent
        anchors.margins: 10
        sourceComponent: ColumnLayout {
            spacing: 8
            ClippingRectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 10
                color: Theme.track
                Face { anchors.centerIn: parent; visible: !shot.hasContent; size: 46 }
                ScreencopyView {
                    id: shot
                    anchors.centerIn: parent
                    captureSource: root.item.source
                    constraintSize: Qt.size(parent.width, parent.height)
                    live: root.selected // the others are a still picture
                }
                Rectangle {
                    anchors { top: parent.top; right: parent.right; margins: 6 }
                    width: Math.max(24, place.implicitWidth + 14)
                    height: 24
                    radius: 8
                    color: root.selected ? Theme.primary : Theme.glass
                    Label { id: place; anchors.centerIn: parent; text: root.item.place; font.pixelSize: 12; font.weight: Font.Bold; color: root.selected ? Theme.onPrimary : Theme.text }
                }
            }
            RowLayout {
                spacing: 8
                Face { size: 24 }
                Label { Layout.fillWidth: true; text: root.item.name; textFormat: Text.PlainText; elide: Text.ElideRight; font.pixelSize: 12; font.weight: root.selected ? Font.Bold : Font.Medium; color: root.selected ? Theme.text : Theme.textDim }
            }
        }
    }
}
