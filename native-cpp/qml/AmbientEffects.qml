import QtQuick

Item {
    id: root
    property var effects: ({})
    property color accent: "#78a8ff"
    property real pointerX: width * 0.5
    property real pointerY: height * 0.5
    property int frame: 0
    property bool motionEnabled: true
    clip: true

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        hoverEnabled: true
        onPositionChanged: {
            root.pointerX = mouse.x
            root.pointerY = mouse.y
        }
    }

    Canvas {
        id: field
        anchors.fill: parent
        renderTarget: Canvas.FramebufferObject
        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            const t = root.frame * 0.018
            const accent = root.accent.toString()
            if (root.effects.gradient) {
                const g = ctx.createLinearGradient(width * (0.12 + Math.sin(t * 0.25) * 0.12), 0,
                                                   width * (0.92 + Math.cos(t * 0.2) * 0.08), height)
                g.addColorStop(0, "#111b34")
                g.addColorStop(0.52, "#14213b")
                g.addColorStop(1, "#101426")
                ctx.fillStyle = g
                ctx.globalAlpha = 0.22
                ctx.fillRect(0, 0, width, height)
                ctx.globalAlpha = 1
            }
            if (root.effects.grid) {
                const step = 38
                for (let x = 0; x < width; x += step) {
                    for (let y = 0; y < height; y += step) {
                        const dx = x - root.pointerX
                        const dy = y - root.pointerY
                        const distance = Math.sqrt(dx * dx + dy * dy)
                        const glow = Math.max(0, 1 - distance / 210)
                        ctx.beginPath()
                        ctx.arc(x, y, 0.8 + glow * 2.1, 0, Math.PI * 2)
                        ctx.fillStyle = root.accent
                        ctx.globalAlpha = 0.10 + glow * 0.46
                        ctx.fill()
                    }
                }
                ctx.globalAlpha = 1
            }
            if (root.effects.zigzag) {
                ctx.beginPath()
                for (let x = -30; x <= width + 30; x += 22) {
                    const y = height * 0.78 + Math.sin(x * 0.014 + t) * 22 + Math.sin(x * 0.035 - t * 0.7) * 9
                    if (x === -30) ctx.moveTo(x, y); else ctx.lineTo(x, y)
                }
                ctx.strokeStyle = root.accent
                ctx.lineWidth = 1.2
                ctx.globalAlpha = 0.17
                ctx.stroke()
                ctx.globalAlpha = 1
            }
            if (root.effects.boids) {
                for (let i = 0; i < 34; ++i) {
                    const x = (width * (0.5 + 0.44 * Math.sin(t * (0.18 + (i % 5) * 0.025) + i * 2.4)) + width) % width
                    const y = height * (0.5 + 0.38 * Math.cos(t * 0.22 + i * 1.73))
                    const dx = x - root.pointerX
                    const dy = y - root.pointerY
                    const repel = Math.max(0, 1 - Math.sqrt(dx * dx + dy * dy) / 140)
                    ctx.save()
                    ctx.translate(x + dx * repel * 0.3, y + dy * repel * 0.3)
                    ctx.rotate(Math.sin(t + i) * 0.4)
                    ctx.beginPath()
                    ctx.moveTo(5, 0); ctx.lineTo(-4, -2.4); ctx.lineTo(-3, 2.4); ctx.closePath()
                    ctx.fillStyle = root.accent
                    ctx.globalAlpha = 0.22
                    ctx.fill()
                    ctx.restore()
                }
            }
            if (root.effects.stars) {
                for (let i = 0; i < 11; ++i) {
                    const travel = (root.frame * (1.3 + i * 0.09) + i * 177) % (width + height)
                    const x = travel - height * 0.5
                    const y = (i * 97 + root.frame * (0.38 + i * 0.03)) % height
                    ctx.beginPath()
                    ctx.moveTo(x, y)
                    ctx.lineTo(x - 34 - i * 2, y - 12 - i * 0.4)
                    ctx.strokeStyle = "#d8eaff"
                    ctx.lineWidth = 1.1
                    ctx.globalAlpha = 0.28 + (i % 3) * 0.12
                    ctx.stroke()
                }
                ctx.globalAlpha = 1
            }
            if (root.effects.beam) {
                for (let i = 0; i < 6; ++i) {
                    const x = ((root.frame * (0.65 + i * 0.16) + i * 190) % (width + 280)) - 140
                    const gradient = ctx.createLinearGradient(x, 0, x + 72, height)
                    gradient.addColorStop(0, "transparent")
                    gradient.addColorStop(0.5, root.accent.toString())
                    gradient.addColorStop(1, "transparent")
                    ctx.beginPath()
                    ctx.moveTo(x, 0); ctx.lineTo(x + 75, height)
                    ctx.strokeStyle = gradient
                    ctx.lineWidth = 2.2
                    ctx.globalAlpha = 0.17
                    ctx.stroke()
                }
                ctx.globalAlpha = 1
            }
            if (root.effects.cursorGlow) {
                const radial = ctx.createRadialGradient(root.pointerX, root.pointerY, 0, root.pointerX, root.pointerY, 190)
                radial.addColorStop(0, root.accent.toString())
                radial.addColorStop(1, "transparent")
                ctx.fillStyle = radial
                ctx.globalAlpha = 0.18
                ctx.fillRect(0, 0, width, height)
                ctx.globalAlpha = 1
            }
        }
    }

    Timer {
        interval: 34
        repeat: true
        running: root.visible && root.motionEnabled
        onTriggered: {
            root.frame = (root.frame + 1) % 100000
            field.requestPaint()
        }
    }
    onEffectsChanged: field.requestPaint()
    onAccentChanged: field.requestPaint()
}
