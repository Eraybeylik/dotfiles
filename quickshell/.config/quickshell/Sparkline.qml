import QtQuick

// Small history graph. `ceiling` fixes the scale; 0 scales to the highest value.
Canvas {
    id: root

    property var values: []
    property real ceiling: 0

    implicitHeight: 48
    onValuesChanged: requestPaint()
    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        if (values.length < 2)
            return;
        const top = ceiling || Math.max(1, ...values), step = width / 39, start = width - (values.length - 1) * step;
        const y = v => height - 2 - (height - 4) * Math.min(1, v / top);
        ctx.beginPath();
        values.forEach((v, i) => i ? ctx.lineTo(start + i * step, y(v)) : ctx.moveTo(start, y(v)));
        ctx.strokeStyle = Theme.primary;
        ctx.lineWidth = 2;
        ctx.lineJoin = "round";
        ctx.stroke();
        ctx.lineTo(width, height);
        ctx.lineTo(start, height);
        ctx.closePath();
        ctx.fillStyle = Qt.alpha(Theme.primary, 0.14);
        ctx.fill();
    }
}
