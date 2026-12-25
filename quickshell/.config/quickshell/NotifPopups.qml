import QtQuick
import Quickshell

// New notifications, one card per app, growing out of the bell.
PillCard {
    id: win

    pill: "bell"
    wanted: Notifs.popups.length > 0
    fullWidth: 400
    fullHeight: Math.min(view.contentHeight + 20, 760)

    ListView {
        id: view
        x: 10
        width: 380
        height: parent.height
        topMargin: 10
        clip: true
        spacing: 8
        interactive: contentHeight > height
        model: ScriptModel { values: Notifs.popups; objectProp: "app" }

        delegate: Column {
            id: group
            required property var modelData
            property bool expanded: false
            // None of them leaves while the pointer is on the group
            function hold(): void { for (const e of modelData.items) e.hovered = over.hovered; }
            onModelDataChanged: hold()
            width: view.width
            spacing: 4

            HoverHandler { id: over; onHoveredChanged: group.hold() }
            Repeater {
                model: ScriptModel { values: group.expanded ? group.modelData.items : group.modelData.items.slice(0, 1) }
                NotifCard { required property var modelData; entry: modelData; width: group.width }
            }
            Rectangle {
                visible: group.modelData.items.length > 1
                width: parent.width
                height: 26
                radius: 10
                color: more.containsMouse ? Theme.hover : Theme.card
                Behavior on color { ColorFade { duration: Theme.fadeFast } }
                Ripple { area: more; radius: 10 }
                Label {
                    anchors.centerIn: parent
                    text: group.expanded ? "󰅃  show less" : `󰅀  +${group.modelData.items.length - 1} more`
                    font.pixelSize: 11
                    color: Theme.primary
                }
                MouseArea { id: more; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: group.expanded = !group.expanded }
            }
        }

        add: Transition { Move { property: "x"; from: 400; to: 0 } }
        remove: Transition { Glide { property: "x"; to: 400; duration: Theme.glideFast; easing.bezierCurve: Theme.curveClose } }
        displaced: Transition { Glide { property: "y" } }
        move: displaced
    }
}
