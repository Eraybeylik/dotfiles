import QtQuick

// Opacity: never runs past its goal
NumberAnimation {
    duration: Theme.fade
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Theme.curveFade
}
