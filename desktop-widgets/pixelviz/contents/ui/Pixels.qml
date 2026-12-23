import QtQuick

// Black and white LED matrix with light strips around it.
Canvas {
    id: scene
    property var levels: []
    readonly property int size: 25                 // dots across the round matrix
    property var bars: new Array(16).fill(0)
    property var caps: new Array(16).fill(0)
    property real bass: 0
    property real mid: 0
    property real treble: 0

    function step(next) {
        for (let i = 0; i < 16; i++) {
            const v = next[i] || 0
            bars[i] = v > bars[i] ? v : Math.max(v, bars[i] - 0.07)
            caps[i] = bars[i] > caps[i] ? bars[i] : Math.max(0, caps[i] - 0.02)
        }
        const mean = (a, b) => bars.slice(a, b).reduce((s, v) => s + v, 0) / (b - a)
        bass = mean(0, 4); mid = mean(4, 11); treble = mean(11, 16)
        requestPaint()
    }
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const g = getContext("2d")
        g.reset()
        const cx = width / 2, cy = height / 2
        const R = Math.min(width, height) / 2 - 2
        const disc = R * 0.74, cell = disc * 2 / size
        const mid_ = (size - 1) / 2
        const white = a => "rgba(255,255,255," + a + ")"

        // matrix: bass in the middle, treble towards both edges, growing from the centre line
        for (let col = 0; col < size; col++) {
            const band = Math.round(Math.abs(col - mid_) / mid_ * 15)
            const half = Math.sqrt(Math.max(0, mid_ * mid_ - (col - mid_) * (col - mid_))) + 0.5
            const lit = bars[band] * half, cap = Math.round(caps[band] * half)
            for (let row = 0; row < size; row++) {
                const dy = Math.abs(row - mid_)
                if (Math.hypot(col - mid_, row - mid_) > mid_ + 0.4) continue
                let a = 0.17
                if (dy < lit) a = 1 - 0.45 * dy / half
                else if (cap > 0 && dy === cap) a = 0.5
                g.fillStyle = white(a)
                g.beginPath()
                g.arc(cx + (col - mid_) * cell, cy + (row - mid_) * cell, cell * 0.36, 0, 2 * Math.PI)
                g.fill()
            }
        }

        // light strips: each fills up along its own arc
        function strip(from, to, level) {
            const rad = d => d * Math.PI / 180
            g.lineCap = "round"
            g.lineWidth = Math.max(4, R * 0.07)
            function arc(a, b, alpha) {
                g.strokeStyle = white(alpha)
                g.beginPath()
                g.arc(cx, cy, R * 0.92, rad(a), rad(b), b < a)
                g.stroke()
            }
            arc(from, to, 0.22)
            if (level > 0.04) arc(from, from + (to - from) * level, 0.35 + 0.65 * level)
        }
        strip(145, 215, bass)          // left, fills upwards
        strip(35, -35, mid)            // right, fills upwards
        strip(248, 292, treble)        // top
        g.fillStyle = white(bass > 0.55 ? 1 : 0.22)     // beat dot
        g.beginPath(); g.arc(cx, cy + R * 0.92, R * 0.05, 0, 2 * Math.PI); g.fill()
    }
}
