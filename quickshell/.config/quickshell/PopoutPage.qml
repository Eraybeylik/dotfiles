import QtQuick

// One of the two pages of a pill. They take turns, so the old one can fade
// while the new one appears.
Loader {
    id: root

    required property Pill pill
    required property var pages // name -> Component
    property string name: ""
    readonly property bool front: pill.page === this
    readonly property bool wanted: front && pill.grown && name !== ""

    // As wide as the pill will be, fixed to the edge that stays
    width: Math.max(implicitWidth, pill.goalWidth)
    x: pill.side === "right" ? parent.width - width : pill.side === "center" ? (parent.width - width) / 2 : 0
    enabled: front
    sourceComponent: pages[name] ?? null
    opacity: wanted ? 1 : 0
    Behavior on opacity {
        SequentialAnimation {
            // The pill gets some room first
            PauseAnimation { duration: root.wanted ? 90 : 0 }
            Fade { duration: root.wanted ? Theme.fadeSlow : Theme.fadeFast }
            ScriptAction { script: if (!root.front) root.name = "" }
        }
    }
}
