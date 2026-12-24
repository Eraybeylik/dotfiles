import QtQuick

// Text that fades over to the next one. `source` is what the text belongs to:
// while it stays the same (a counter in a title), the text just changes.
Item {
    id: root

    property var source: null
    property string text: ""
    property color color: Theme.textDim
    property string old: ""
    property string shown: ""
    property var shownSource: null

    implicitWidth: next.implicitWidth
    implicitHeight: next.implicitHeight

    onTextChanged: settle.restart()
    onSourceChanged: settle.restart()
    Component.onCompleted: { shown = text; shownSource = source; }

    // Window and title do not change in the same moment
    Timer {
        id: settle
        interval: 20
        onTriggered: {
            if (root.source !== root.shownSource && root.text !== root.shown) {
                root.old = root.shown;
                swap.restart();
            }
            root.shownSource = root.source;
            root.shown = root.text;
        }
    }
    ParallelAnimation {
        id: swap
        Fade { target: past; property: "opacity"; from: 1; to: 0 }
        Fade { target: next; property: "opacity"; from: 0; to: 1; duration: Theme.fadeSlow }
        Glide { target: slide; property: "y"; from: 8; to: 0 }
    }

    component Line: Label {
        width: root.width
        elide: Text.ElideRight
        textFormat: Text.PlainText
        color: root.color
    }
    Line { id: past; text: root.old; opacity: 0; y: slide.y - 8 }
    Line { id: next; text: root.shown; transform: Translate { id: slide } }
}
