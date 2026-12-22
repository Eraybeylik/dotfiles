import QtQuick
import QtQuick.Layouts

// Month grid, weeks start on Monday. Scroll or arrows change the month,
// a click on the title returns to today.
ColumnLayout {
    id: root

    required property date today
    property int offset: 0
    readonly property date month: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    readonly property int lead: (month.getDay() + 6) % 7
    property int pending: 0
    property int direction: 1

    function go(target: int): void {
        if (target === pending)
            return;
        direction = target > pending ? 1 : -1;
        pending = target;
        slide.restart();
    }

    function reset(): void {
        slide.stop();
        offset = pending = 0;
        grid.opacity = 1;
        shift.x = 0;
    }

    spacing: 6

    SequentialAnimation {
        id: slide
        ParallelAnimation {
            NumberAnimation { target: grid; property: "opacity"; to: 0; duration: 80 }
            NumberAnimation { target: shift; property: "x"; to: -24 * root.direction; duration: 80 }
        }
        ScriptAction { script: { root.offset = root.pending; shift.x = 24 * root.direction; } }
        ParallelAnimation {
            NumberAnimation { target: grid; property: "opacity"; to: 1; duration: 180 }
            NumberAnimation { target: shift; property: "x"; to: 0; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curveOpen }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 2

        Label {
            Layout.fillWidth: true
            Layout.leftMargin: 10
            text: Qt.formatDate(root.month, "MMMM yyyy")
            font.pixelSize: 15
            font.weight: Font.Bold
            color: root.offset === 0 ? Theme.text : Theme.primary

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.go(0)
            }
        }
        IconButton { icon: "󰅁"; onClicked: root.go(root.pending - 1) }
        IconButton { icon: "󰅂"; onClicked: root.go(root.pending + 1) }
    }

    Grid {
        id: grid
        columns: 7
        spacing: 2
        transform: Translate { id: shift }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            property real turned: 0
            onWheel: event => {
                turned += event.angleDelta.y;
                if (Math.abs(turned) < 120)
                    return;
                root.go(root.pending + (turned < 0 ? 1 : -1));
                turned = 0;
            }
        }

        Repeater {
            model: 7
            Label {
                required property int index
                width: 38
                height: 24
                horizontalAlignment: Text.AlignHCenter
                text: Qt.locale().dayName((index + 1) % 7, Locale.ShortFormat).slice(0, 2)
                font.pixelSize: 11
                color: Theme.outline
            }
        }

        Repeater {
            model: 42
            Rectangle {
                id: cell
                required property int index
                readonly property date day: new Date(root.month.getFullYear(), root.month.getMonth(), index - root.lead + 1)
                readonly property bool inMonth: day.getMonth() === root.month.getMonth()
                readonly property bool isToday: day.toDateString() === root.today.toDateString()

                width: 38
                height: 32
                radius: 10
                color: isToday ? Theme.primary : hover.hovered ? Theme.hover : "transparent"

                HoverHandler { id: hover }

                Label {
                    anchors.centerIn: parent
                    text: cell.day.getDate()
                    font.weight: cell.isToday ? Font.Bold : Font.Medium
                    color: cell.isToday ? Theme.onPrimary : !cell.inMonth ? Qt.alpha(Theme.outline, 0.45) : cell.index % 7 > 4 ? Theme.textDim : Theme.text
                }
            }
        }
    }
}
