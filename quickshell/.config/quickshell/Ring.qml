import QtQuick
import QtQuick.Shapes

// Gauge with an icon in the middle and its value below.
Item {
    id: root

    property real value: 0 // 0..1
    property string icon: ""
    property string text: ""
    property string label: ""
    property color color: Theme.primary
    property real shown: value
    Behavior on shown { Glide {} }

    implicitWidth: 72
    implicitHeight: 104

    component Arc: ShapePath {
        id: arc
        property real sweep: 270
        fillColor: "transparent"
        strokeWidth: 6
        capStyle: ShapePath.RoundCap
        PathAngleArc { centerX: 32; centerY: 32; radiusX: 28; radiusY: 28; startAngle: 135; sweepAngle: arc.sweep }
    }
    Shape {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 64
        height: 64
        preferredRendererType: Shape.CurveRenderer
        Arc { strokeColor: Theme.track }
        Arc { strokeColor: root.color; sweep: 270 * Math.max(0.01, Math.min(1, root.shown)) }
        Label { anchors.centerIn: parent; text: root.icon; font.pixelSize: 20; color: Theme.textDim }
    }
    Label { anchors.horizontalCenter: parent.horizontalCenter; y: 64; text: root.text; font.weight: Font.Bold }
    Label { anchors.horizontalCenter: parent.horizontalCenter; y: 83; text: root.label; font.pixelSize: 11; color: Theme.outline }
}
