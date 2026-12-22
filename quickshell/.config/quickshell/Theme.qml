pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Colors come from matugen/palette.json, the same source as every other app.
Singleton {
    id: root

    property var palette: ({})
    function c(name: string): color {
        return palette[name]?.default.color ?? "#ff00ff";
    }

    readonly property color surface: c("surface")
    readonly property color glass: Qt.alpha(surface, 0.86)
    readonly property color text: c("on_surface")
    readonly property color textDim: c("on_surface_variant")
    readonly property color outline: c("outline")
    readonly property color border: c("outline_variant")
    readonly property color primary: c("primary")
    readonly property color onPrimary: c("on_primary")
    readonly property color tertiary: c("tertiary")
    readonly property color error: c("error")
    readonly property color warning: "#e5c07b"
    readonly property color hover: Qt.alpha(text, 0.08)
    readonly property color track: Qt.alpha(text, 0.14)
    readonly property color card: Qt.alpha(text, 0.04)

    readonly property string font: "GeistMono Nerd Font"
    readonly property int radius: 12

    // Material 3 "expressive" curves, as used by caelestia-dots/shell
    readonly property var curveOpen: [0.38, 1.21, 0.22, 1, 1, 1]
    readonly property var curveClose: [0.3, 0, 0.8, 0.15, 1, 1]
    readonly property var curveStandard: [0.2, 0, 0, 1, 1, 1]

    FileView {
        path: Quickshell.env("HOME") + "/.config/matugen/palette.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.palette = JSON.parse(text()).colors
    }
}
