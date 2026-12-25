import QtQuick

// A pill growing into a panel and shrinking back
NumberAnimation {
    required property bool grown
    duration: grown ? Theme.moveFast : Theme.glideFast * 1.25
    easing.type: Easing.BezierSpline
    easing.bezierCurve: grown ? Theme.curveOpen : Theme.curveStandard
}
