import QtQuick

// Position and size: runs slightly past its goal and settles
NumberAnimation {
    duration: Theme.move
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Theme.curveOpen
}
