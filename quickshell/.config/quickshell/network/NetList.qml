import QtQuick
import Quickshell
import qs

// Keyboard list with a mark that glides from row to row. The mark belongs to a
// connection, not to a place: it stays on it when the rows change order.
ListView {
    id: root

    property string empty: ""
    required property var rows
    required property string key // property that tells the rows apart
    property string marked: ""
    property point pointer: Qt.point(-1, -1)

    function mark(i: int): void {
        if (i < 0 || i >= rows.length)
            return;
        marked = rows[i][key];
        currentIndex = i;
    }
    // Rows that move below a resting pointer do not count as hovering
    function hover(i: int, at: point): void {
        const moved = pointer.x >= 0 && Math.abs(at.x - pointer.x) + Math.abs(at.y - pointer.y) > 1;
        pointer = at;
        if (moved)
            mark(i);
    }
    onRowsChanged: Qt.callLater(follow)
    function follow(): void {
        const i = rows.findIndex(r => r[key] === marked);
        mark(i < 0 ? Math.max(0, Math.min(currentIndex, rows.length - 1)) : i);
    }

    model: ScriptModel { values: root.rows; objectProp: root.key }
    Keys.onUpPressed: mark(currentIndex - 1)
    Keys.onDownPressed: mark(currentIndex + 1)

    implicitHeight: Math.max(120, Math.min(8 * 54, contentHeight))
    focus: true
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    keyNavigationEnabled: false
    highlightMoveDuration: Theme.glideFast
    highlightMoveVelocity: -1
    highlightResizeDuration: 0
    highlight: Item {
        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 14
            color: Qt.alpha(Theme.primary, 0.16)
            border.width: 1
            border.color: Qt.alpha(Theme.primary, 0.35)
        }
    }
    Label { anchors.centerIn: parent; visible: root.count === 0; text: root.empty; color: Theme.outline }
}
