import QtQuick

// One island of the bar. It keeps its entries in a strip and grows into the popout of the
// entry in use: the edge named by `side` stays where it is, the neighbours make way.
Rectangle {
    id: root

    required property var bar
    property string side: "left"   // edge that stays: left, right, center
    property real anchor: 0        // where that edge is
    property bool shown: true
    property bool keep: false      // the strip stays visible above the page
    property real pageTop: 0
    property real stripShift: 0    // the strip moves down this far while the pill is grown
    property real pad: 6
    property bool lent: false      // a PillCard is standing in for this pill
    default property alias entries: strip.data
    readonly property Item strip: strip

    readonly property bool grown: bar.open && bar.host === this
    readonly property alias over: hover.hovered
    readonly property real restWidth: shown ? strip.width + pad * 2 : 0
    readonly property real goalWidth: grown ? Math.max(page.implicitWidth, keep ? restWidth : 0) : restWidth
    readonly property real goalX: side === "right" ? anchor - goalWidth : side === "center" ? anchor - goalWidth / 2 : anchor
    // Space it takes from its neighbours, gap included
    readonly property real span: width + 8 * Math.min(1, width / 34)
    property PopoutPage page: pageA // the one of the two pages in front

    function show(name: string): void {
        if (page.name && page.name !== name)
            page = page === pageA ? pageB : pageA;
        page.name = name;
    }

    x: side === "right" ? anchor - width : side === "center" ? anchor - width / 2 : anchor
    y: bar.hidden && !grown ? -Theme.barHeight - 2 : Theme.barMargin
    z: grown ? 2 : width > restWidth + 1 ? 1 : 0
    width: goalWidth
    height: grown ? pageTop + page.implicitHeight : Theme.barHeight
    radius: Theme.barHeight / 2
    color: Theme.glass
    border { width: 1; color: Theme.border }
    clip: true
    visible: width >= 1 && opacity > 0
    opacity: lent || bar.covers(this) ? 0 : 1

    Behavior on opacity { enabled: !root.lent; Fade { duration: Theme.fadeFast } }
    Behavior on y { Glide {} }
    Behavior on width { Resize { grown: root.grown } }
    Behavior on height {
        Resize {
            grown: root.grown
            onRunningChanged: if (!running && !root.grown) root.page.name = ""
        }
    }

    HoverHandler {
        id: hover
        onHoveredChanged: hovered ? root.bar.stay() : root.bar.leave()
    }

    Row {
        id: strip
        readonly property Pill pill: root
        z: root.keep ? 1 : 0
        x: root.side === "right" ? parent.width - width - root.pad : root.side === "center" ? (parent.width - width) / 2 : root.pad
        y: root.grown ? root.stripShift : 0
        height: Theme.barHeight
        opacity: root.keep || !root.grown ? 1 : 0
        Behavior on opacity { Fade { duration: root.grown ? Theme.fadeFast : Theme.fadeSlow } }
        Behavior on y { Glide {} }
    }

    Item {
        y: root.pageTop
        width: parent.width
        height: parent.height - y
        // A click on an empty place: near the top it is meant for the entry below, else it pins
        MouseArea {
            anchors.fill: parent
            enabled: root.grown
            onClicked: event => {
                if (root.bar.pinned)
                    return;
                if (!root.keep && event.y < Theme.barHeight + 10)
                    root.bar.item.clicked(event);
                else
                    root.bar.pin(root.bar.item, root.bar.current);
            }
        }
        PopoutPage { id: pageA; pill: root; pages: root.bar.pages }
        PopoutPage { id: pageB; pill: root; pages: root.bar.pages }
    }
}
