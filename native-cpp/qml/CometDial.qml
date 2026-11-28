import QtQuick

Item {
    id: root
    property real progress: 0.65
    property color accent: "#6e9fff"
    property string centerText: "25:00"
    property int phase: 0
    implicitWidth: 112
    implicitHeight: 112

    Canvas {
        id: dial
        anchors.fill: parent
        onPaint: {
            const c = getContext("2d")
            c.clearRect(0, 0, width, height)
            const cx = width / 2
            const cy = height / 2
            const radius = Math.min(width, height) * 0.39
            const start = -Math.PI / 2
            const end = start + Math.max(0, Math.min(1, root.progress)) * Math.PI * 2
            c.lineCap = "round"
            c.lineWidth = 6
            c.beginPath()
            c.arc(cx, cy, radius, 0, Math.PI * 2)
            c.strokeStyle = "#263650"
            c.stroke()
            c.save()
            c.shadowColor = root.accent.toString()
            c.shadowBlur = 12
            c.beginPath()
            c.arc(cx, cy, radius, start, end, false)
            c.strokeStyle = root.accent.toString()
            c.lineWidth = 6
            c.stroke()
            c.restore()
            const hx = cx + Math.cos(end) * radius
            const hy = cy + Math.sin(end) * radius
            for (let i = 3; i >= 0; --i) {
                const t = end - i * 0.065
                const tx = cx + Math.cos(t) * radius
                const ty = cy + Math.sin(t) * radius
                c.beginPath()
                c.arc(tx, ty, 1.4 + (3 - i) * 0.55, 0, Math.PI * 2)
                c.fillStyle = root.accent.toString()
                c.globalAlpha = 0.14 + (3 - i) * 0.18
                c.fill()
            }
            c.globalAlpha = 1
            c.beginPath()
            c.arc(hx, hy, 3.2 + Math.sin(root.phase * 0.12) * 0.8, 0, Math.PI * 2)
            c.fillStyle = "#ffffff"
            c.shadowColor = root.accent.toString()
            c.shadowBlur = 10
            c.fill()
            c.shadowBlur = 0
        }
    }
    Text {
        anchors.centerIn: parent
        text: root.centerText
        color: "#f4f7ff"
        font.pixelSize: 17
        font.bold: true
        font.family: "Consolas"
    }
    Timer {
        interval: 40
        repeat: true
        running: root.visible
        onTriggered: { root.phase++; dial.requestPaint() }
    }
    onProgressChanged: dial.requestPaint()
    onAccentChanged: dial.requestPaint()
}
