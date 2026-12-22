import QtQuick

// A ring filled to `value` (0 to 1), clockwise from the top.
Canvas {
    id: root

    property int size: 24
    property int thickness: 3
    property real value: 0
    property color color
    property color track

    implicitWidth: size
    implicitHeight: size
    onValueChanged: requestPaint()
    onColorChanged: requestPaint()
    onTrackChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        const r = (size - thickness) / 2;
        ctx.reset();
        ctx.lineWidth = thickness;
        ctx.lineCap = "round";
        ctx.strokeStyle = track;
        ctx.beginPath();
        ctx.arc(size / 2, size / 2, r, 0, 2 * Math.PI);
        ctx.stroke();
        if (value <= 0)
            return;
        ctx.strokeStyle = color;
        ctx.beginPath();
        ctx.arc(size / 2, size / 2, r, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * Math.min(value, 1));
        ctx.stroke();
    }
}
