import QtQuick
import QtQuick.Shapes

// A wave that spreads from the point where `area` was pressed.
// Place it below the content of the button; `radius` follows the button's corners.
Item {
    id: root

    required property MouseArea area
    property real radius: 10
    property color color: Theme.text
    property point origin
    property real spread: 0
    property real strength: 0

    anchors.fill: parent

    Connections {
        target: root.area
        function onPressed(event: var): void {
            root.origin = root.area.mapToItem(root, event.x, event.y);
            wave.restart();
        }
    }

    ParallelAnimation {
        id: wave
        Fade { target: root; property: "spread"; from: 0; to: 1; duration: Theme.move }
        SequentialAnimation {
            PropertyAction { target: root; property: "strength"; value: 0.16 }
            PauseAnimation { duration: Theme.fadeFast }
            Fade { target: root; property: "strength"; to: 0; duration: Theme.move }
        }
    }

    Loader {
        anchors.fill: parent
        active: root.strength > 0
        sourceComponent: Shape {
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: -1
                fillGradient: RadialGradient {
                    centerX: root.origin.x
                    centerY: root.origin.y
                    focalX: centerX
                    focalY: centerY
                    // Far enough to reach the opposite corner
                    centerRadius: Math.max(1, root.spread * Math.hypot(Math.max(centerX, root.width - centerX), Math.max(centerY, root.height - centerY)) * 1.05)
                    GradientStop { position: 0; color: Qt.alpha(root.color, root.strength) }
                    GradientStop { position: 0.97; color: Qt.alpha(root.color, root.strength) }
                    GradientStop { position: 1; color: Qt.alpha(root.color, 0) }
                }
                PathRectangle { width: root.width; height: root.height; radius: Math.min(root.radius, root.height / 2) }
            }
        }
    }
}
