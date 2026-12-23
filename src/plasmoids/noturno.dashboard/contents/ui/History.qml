import QtQuick

// Line with the last two minutes, always on a 0 to 100% scale
Canvas {
    id: chart
    property var points: []
    property color tint: "#3987e5"
    property int maximum: 60
    // point under the mouse (-1 = none)
    readonly property int target: {
        if (!mouse.hovered || points.length < 2) return -1
        const i = Math.round(mouse.point.position.x / width * (maximum - 1)) - (maximum - points.length)
        return i >= 0 && i < points.length ? i : -1
    }
    HoverHandler { id: mouse }

    onPointsChanged: requestPaint()
    onTargetChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const g = getContext("2d")
        g.reset()
        const m = 3, h = height - m * 2
        g.strokeStyle = "rgba(255,255,255,0.12)"
        g.lineWidth = 1
        g.beginPath(); g.moveTo(0, height - 0.5); g.lineTo(width, height - 0.5); g.stroke()
        if (points.length < 2) return
        const x = i => (i + maximum - points.length) / (maximum - 1) * (width - m)
        const y = v => m + h - Math.max(0, Math.min(100, v)) / 100 * h
        g.beginPath()
        for (let i = 0; i < points.length; i++) i ? g.lineTo(x(i), y(points[i])) : g.moveTo(x(i), y(points[i]))
        g.strokeStyle = tint; g.lineWidth = 2; g.lineJoin = "round"; g.stroke()
        g.lineTo(x(points.length - 1), height); g.lineTo(x(0), height); g.closePath()
        g.fillStyle = Qt.rgba(tint.r, tint.g, tint.b, 0.14); g.fill()
        const p = target >= 0 ? target : points.length - 1
        if (target >= 0) {
            g.strokeStyle = "rgba(255,255,255,0.35)"; g.lineWidth = 1
            g.beginPath(); g.moveTo(x(p), 0); g.lineTo(x(p), height); g.stroke()
        }
        g.fillStyle = tint
        g.beginPath(); g.arc(x(p), y(points[p]), 3, 0, Math.PI * 2); g.fill()
    }
}
