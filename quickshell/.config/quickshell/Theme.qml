pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Colors come from matugen/palette.json, the same source as every other app.
Singleton {
    id: root

    property var palette: ({})
    property string current: "" // id of the theme in themes.json
    readonly property bool mono: current === "mono"
    readonly property url penguin: Qt.resolvedUrl(mono ? "sprites/penguin-mono.png" : "sprites/penguin.png")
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
    readonly property color warning: c("ansi3")
    readonly property color hover: Qt.alpha(text, 0.08)
    readonly property color track: Qt.alpha(text, 0.14)
    readonly property color card: Qt.alpha(text, 0.04)

    readonly property string font: "GeistMono Nerd Font"
    readonly property int radius: 12

    // ---- bar ----
    readonly property int barHeight: 34
    readonly property int barMargin: 16
    readonly property int edgeRadius: 22 // where a drawer meets the edge of the screen

    // ---- motion ----
    // Every animation uses one of three kinds, see Move, Glide and Fade.
    // Curves and times are the Material 3 "expressive" ones of caelestia-dots/shell.
    readonly property real tempo: 1.2 // 1 = the original times, higher = slower
    readonly property int moveFast: 350 * tempo
    readonly property int move: 500 * tempo
    readonly property int moveSlow: 650 * tempo
    readonly property int glideFast: 200 * tempo
    readonly property int glide: 320 * tempo
    readonly property int fadeFast: 150 * tempo
    readonly property int fade: 200 * tempo
    readonly property int fadeSlow: 300 * tempo
    readonly property var curveOpen: [0.38, 1.21, 0.22, 1, 1, 1]
    readonly property var curveClose: [0.3, 0, 0.8, 0.15, 1, 1]
    readonly property var curveStandard: [0.2, 0, 0, 1, 1, 1]
    readonly property var curveFade: [0.34, 0.8, 0.34, 1, 1, 1]

    FileView {
        path: Quickshell.env("HOME") + "/.config/matugen/palette.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const file = JSON.parse(text());
            root.palette = file.colors;
            root.current = file.theme;
        }
    }
}
