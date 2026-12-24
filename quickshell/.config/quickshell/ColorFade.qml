import QtQuick

ColorAnimation {
    duration: Theme.fade
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Theme.curveFade
}
