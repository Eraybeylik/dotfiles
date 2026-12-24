import QtQuick

// One of the two pages of the popout. They take turns, so the old one can fade
// while the new one appears.
Loader {
    id: root

    required property var bar
    required property var pages // name -> Component
    property string name: ""
    readonly property bool front: bar.page === this

    // Slides out of the bar together with the edge of the popout
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    enabled: front
    sourceComponent: pages[name] ?? null
    opacity: front && bar.open && name ? 1 : 0
    Behavior on opacity {
        Fade {
            duration: root.front && root.bar.open ? Theme.fadeSlow : Theme.fadeFast
            onRunningChanged: if (!running && !root.front) root.name = ""
        }
    }
}
