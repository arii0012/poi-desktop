import QtQuick

Item {
    id: root
    property color accent: "#9b72ff"
    property color glowColor: "#55ddff"
    property real intensity: 1.0
    property real speed: 1.0
    property bool energized: false
    property int frame: 0

    Canvas {
        id: electricCanvas
        anchors.fill: parent
        renderTarget: Canvas.FramebufferObject
        antialiasing: true
        onPaint: {
            const c = getContext("2d")
            c.clearRect(0, 0, width, height)
            const t = root.frame * 0.045 * root.speed
            const s = Math.min(width, height)
            const cx = width * 0.5
            const cy = height * 0.5
            const k = s / 512
            const pulse = 0.72 + Math.sin(t * 1.7) * 0.16 + (root.energized ? 0.22 : 0)

            const grad = c.createLinearGradient(width*0.18, height*0.18, width*0.82, height*0.86)
            grad.addColorStop(0, "#f2a4ff")
            grad.addColorStop(0.42, root.accent)
            grad.addColorStop(1, root.glowColor)

            // Soft halo behind the mark.
            c.save()
            c.translate(cx, cy)
            c.scale(k, k)
            c.translate(-256, -256)
            c.globalAlpha = 0.24 * pulse * root.intensity
            const halo = c.createRadialGradient(270, 250, 12, 270, 250, 190)
            halo.addColorStop(0, root.glowColor)
            halo.addColorStop(1, "transparent")
            c.fillStyle = halo
            c.fillRect(40, 40, 432, 432)
            c.globalAlpha = 1

            // The same P silhouette as the static app avatar.
            c.lineCap = "round"
            c.lineJoin = "round"
            c.strokeStyle = grad
            c.lineWidth = 37
            c.shadowColor = root.glowColor
            c.shadowBlur = (10 + 12 * pulse) * root.intensity
            c.beginPath()
            c.moveTo(167, 391)
            c.lineTo(167, 122)
            c.lineTo(290, 122)
            c.bezierCurveTo(362, 122, 406, 162, 406, 226)
            c.bezierCurveTo(406, 290, 362, 331, 290, 331)
            c.lineTo(225, 331)
            c.stroke()

            // Orbit ring.
            c.lineWidth = 20
            c.globalAlpha = 0.92
            c.beginPath()
            c.ellipse(256, 258, 190, 113, -0.27, 0.22, Math.PI * 1.86)
            c.stroke()
            c.globalAlpha = 1

            // Animated electric arcs leap from the P outline and orbit.
            c.lineWidth = 2.4
            c.shadowBlur = 14 * root.intensity
            for (let a = 0; a < 7; ++a) {
                const phase = t * (1.1 + a * 0.08) + a * 1.71
                const px = 130 + ((a * 73 + Math.floor(t * 18)) % 255)
                const py = 115 + ((a * 47 + Math.floor(t * 13)) % 270)
                const len = 17 + (a % 3) * 9
                c.globalAlpha = (0.25 + 0.55 * Math.abs(Math.sin(phase))) * root.intensity
                c.beginPath()
                c.moveTo(px, py)
                c.lineTo(px + Math.sin(phase) * len * 0.35, py - len * 0.42)
                c.lineTo(px + Math.cos(phase * 1.4) * len * 0.7, py - len)
                c.lineTo(px + Math.sin(phase * 0.8) * len, py - len * 1.35)
                c.stroke()
            }
            c.globalAlpha = 1

            // Bright travelling spark on the orbital path.
            const orbit = t * 1.3
            const sx = 256 + Math.cos(orbit) * 190
            const sy = 258 + Math.sin(orbit) * 113
            c.fillStyle = "#ffffff"
            c.shadowColor = root.glowColor
            c.shadowBlur = 24 * root.intensity
            c.beginPath()
            c.arc(sx, sy, 4.5 + pulse * 2, 0, Math.PI * 2)
            c.fill()
            c.restore()
        }
    }

    NumberAnimation {
        target: root
        property: "intensity"
        from: 0.9; to: 1.08; duration: 1800
        loops: Animation.Infinite
        easing.type: Easing.InOutSine
    }
    Timer {
        interval: 33
        repeat: true
        running: root.visible
        onTriggered: { root.frame = (root.frame + 1) % 100000; electricCanvas.requestPaint() }
    }
    HoverHandler { onHoveredChanged: root.energized = hovered }
    Behavior on intensity { NumberAnimation { duration: 220 } }
}
