import QtQuick
import QtQuick.Shapes

// Background of a panel that grows out of the right side of the screen. The curves that
// join it to the edge are drawn around its own area.
Item {
    id: root

    property string corner: "" // "", top, bottom: the corner of the screen it fills

    readonly property var lines: {
        // Everything shrinks along while the drawer is still small
        const f = Math.min(1, width / 34, height / 34), k = Theme.edgeRadius * f, c = Theme.radius * f;
        const l = 0.5, r = width + 0.5, t = corner === "top" ? -0.5 : 0.5, b = corner === "bottom" ? height + 0.5 : height - 0.5;
        const j = corner ? k : c; // joint with the right side
        const first = corner === "top" ? `M ${l - k} ${t} A ${k} ${k} 0 0 1 ${l} ${t + k}`
            : `M ${r} ${t - j} A ${j} ${j} 0 0 1 ${r - j} ${t} H ${l + c} A ${c} ${c} 0 0 0 ${l} ${t + c}`;
        const last = corner === "bottom" ? `V ${b - k} A ${k} ${k} 0 0 1 ${l - k} ${b}`
            : `V ${b - c} A ${c} ${c} 0 0 0 ${l + c} ${b} H ${r - j} A ${j} ${j} 0 0 1 ${r} ${b + j}`;
        // Closed one pixel further out, past the edge
        const close = (corner === "bottom" ? `V ${b + 0.5} ` : "") + `H ${r + 0.5} V ${corner === "top" ? `${t - 0.5} H ${l - k}` : t - j} Z`;
        return { edge: `${first} ${last}`, area: `${first} ${last} ${close}` };
    }

    Shape {
        anchors.fill: parent
        visible: root.width >= 1 && root.height >= 1
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: Theme.glass
            strokeWidth: -1
            PathSvg { path: root.lines.area }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.border
            strokeWidth: 1
            PathSvg { path: root.lines.edge }
        }
    }
}
