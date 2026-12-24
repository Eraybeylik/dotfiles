import QtQuick

// Position and size where running past the goal would look wrong
NumberAnimation {
    duration: Theme.glide
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Theme.curveStandard
}
