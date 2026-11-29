import QtQuick

Item {
    id: root
    property var effects: ({})
    property color accent: "#78a8ff"
    property real pointerX: width * 0.5
    property real pointerY: height * 0.5
    property int frame: 0
    property bool motionEnabled: true
    property bool pointerDirty: false
    // Static backgrounds are painted once. Only explicitly animated effects run a timer.
    property bool hasAnimatedEffects: effects.boids || effects.beam || effects.stars ||
                                      effects.zigzag || effects.plasma || effects.flux ||
                                      effects.liquid || effects.dotfield || effects.rings
    clip: true

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        hoverEnabled: true
        onPositionChanged: {
            root.pointerX = mouse.x
            root.pointerY = mouse.y
            // Do not repaint the full-window canvas at mouse-event frequency.
            if (root.motionEnabled && (root.effects.grid || root.effects.cursorGlow))
                root.pointerDirty = true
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
                g.addColorStop(0, Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.20).toString())
                g.addColorStop(0.52, "#17264a")
                g.addColorStop(1, "#111426")
                ctx.fillStyle = g
                ctx.globalAlpha = 0.48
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
                        ctx.globalAlpha = 0.16 + glow * 0.68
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
                    ctx.globalAlpha = 0.38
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
                    ctx.globalAlpha = 0.48 + (i % 3) * 0.14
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
                    ctx.globalAlpha = 0.32
                    ctx.stroke()
                }
                ctx.globalAlpha = 1
            }
            if (root.effects.plasma) {
                for (let band = 0; band < 4; ++band) {
                    const yBase = height * (0.32 + band * 0.13)
                    ctx.beginPath()
                    for (let x = 0; x <= width; x += 8) {
                        const wave = Math.sin(x * (0.006 + band * 0.001) + t * (1.0 + band * 0.16)) * (18 + band * 7)
                                   + Math.sin(x * 0.017 - t * 1.4 + band) * 7
                        if (x === 0) ctx.moveTo(x, yBase + wave); else ctx.lineTo(x, yBase + wave)
                    }
                    const grad = ctx.createLinearGradient(0, yBase - 34, 0, yBase + 34)
                    grad.addColorStop(0, "transparent")
                    grad.addColorStop(0.5, root.accent.toString())
                    grad.addColorStop(1, "transparent")
                    ctx.strokeStyle = grad
                    ctx.lineWidth = 2.2 + band * 0.45
                    ctx.globalAlpha = 0.26
                    ctx.stroke()
                }
                ctx.globalAlpha = 1
            }
            if (root.effects.flux) {
                for (let strand = 0; strand < 13; ++strand) {
                    ctx.beginPath()
                    for (let x = 0; x <= width; x += 12) {
                        const nx = x / Math.max(1, width)
                        const y = height * (0.5 + 0.24 * Math.sin(nx * 5.2 + t * 0.7 + strand * 0.28)
                                  + 0.07 * Math.sin(nx * 12 - t * 1.1 + strand))
                        if (x === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y)
                    }
                    ctx.strokeStyle = strand % 3 === 0 ? "#d9efff" : root.accent.toString()
                    ctx.lineWidth = strand % 3 === 0 ? 1.6 : 0.85
                    ctx.globalAlpha = 0.13 + (strand % 4) * 0.045
                    ctx.stroke()
                }
                ctx.globalAlpha = 1
            }
            if (root.effects.liquid) {
                for (let blob = 0; blob < 5; ++blob) {
                    const x = width * (0.16 + blob * 0.18) + Math.sin(t * 0.42 + blob * 1.7) * width * 0.07
                    const y = height * (0.38 + 0.22 * Math.sin(t * 0.31 + blob * 2.1))
                    const radius = Math.min(width, height) * (0.17 + 0.025 * Math.sin(t + blob))
                    const glow = ctx.createRadialGradient(x, y, radius * 0.05, x, y, radius)
                    glow.addColorStop(0, Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.34).toString())
                    glow.addColorStop(0.45, Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.14).toString())
                    glow.addColorStop(1, "transparent")
                    ctx.fillStyle = glow
                    ctx.globalAlpha = 0.82
                    ctx.fillRect(x - radius, y - radius, radius * 2, radius * 2)
                }
                ctx.globalAlpha = 1
            }
            if (root.effects.dotfield) {
                const spacing = 26
                for (let x = spacing / 2; x < width; x += spacing) {
                    for (let y = spacing / 2; y < height; y += spacing) {
                        const dx = x - root.pointerX, dy = y - root.pointerY
                        const dist = Math.sqrt(dx * dx + dy * dy)
                        const pulse = 0.5 + 0.5 * Math.sin(t * 1.8 + x * 0.02 + y * 0.016)
                        const radius = 0.8 + pulse * 1.5 + Math.max(0, 1 - dist / 170) * 2.4
                        ctx.beginPath()
                        ctx.arc(x, y, radius, 0, Math.PI * 2)
                        ctx.fillStyle = root.accent
                        ctx.globalAlpha = 0.18 + pulse * 0.18 + Math.max(0, 1 - dist / 170) * 0.36
                        ctx.fill()
                    }
                }
                ctx.globalAlpha = 1
            }
            if (root.effects.rings) {
                const cx = width * (0.5 + Math.sin(t * 0.17) * 0.09)
                const cy = height * (0.5 + Math.cos(t * 0.19) * 0.08)
                for (let ring = 0; ring < 8; ++ring) {
                    const radius = 22 + ring * 22 + (root.frame * 0.45 % 22)
                    ctx.beginPath()
                    ctx.save()
                    ctx.translate(cx, cy)
                    ctx.rotate(t * 0.12 + ring * 0.08)
                    ctx.moveTo(radius * 1.38, 0)
                    ctx.bezierCurveTo(radius * 1.38, radius * 0.72, -radius * 1.38, radius * 0.72, -radius * 1.38, 0)
                    ctx.bezierCurveTo(-radius * 1.38, -radius * 0.72, radius * 1.38, -radius * 0.72, radius * 1.38, 0)
                    ctx.restore()
                    ctx.strokeStyle = ring % 2 ? "#d9eaff" : root.accent
                    ctx.lineWidth = ring % 2 ? 0.8 : 1.35
                    ctx.globalAlpha = 0.28 - ring * 0.018
                    ctx.stroke()
                }
                ctx.globalAlpha = 1
            }
            if (root.effects.cursorGlow) {
                const radial = ctx.createRadialGradient(root.pointerX, root.pointerY, 0, root.pointerX, root.pointerY, 190)
                radial.addColorStop(0, root.accent.toString())
                radial.addColorStop(1, "transparent")
                ctx.fillStyle = radial
                ctx.globalAlpha = 0.26
                ctx.fillRect(0, 0, width, height)
                ctx.globalAlpha = 1
            }
        }
    }

    Timer {
        // Coalesce pointer-driven canvas redraws to at most ~11 FPS.
        interval: 90
        repeat: false
        running: root.visible && root.motionEnabled && root.pointerDirty
        onTriggered: {
            root.pointerDirty = false
            field.requestPaint()
        }
    }

    Timer {
        // 12.5 FPS is enough for decorative background motion and avoids a
        // full-window Canvas redraw on every display frame.
        interval: 80
        repeat: true
        running: root.visible && root.motionEnabled && root.hasAnimatedEffects
        onTriggered: {
            root.frame = (root.frame + 1) % 100000
            field.requestPaint()
        }
    }
    onEffectsChanged: field.requestPaint()
    onAccentChanged: field.requestPaint()
}
