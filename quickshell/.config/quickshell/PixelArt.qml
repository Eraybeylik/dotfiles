import QtQuick

// One frame of a horizontal pixel-art sheet, scaled without smoothing.
Image {
    property int frame: 0
    property size cell
    property int factor: 2

    width: cell.width * factor
    height: cell.height * factor
    sourceClipRect: Qt.rect(frame * cell.width, 0, cell.width, cell.height)
    smooth: false
    mipmap: false
}
