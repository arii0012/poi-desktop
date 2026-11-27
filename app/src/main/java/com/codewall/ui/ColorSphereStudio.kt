package com.codewall.ui

import android.content.Context
import android.graphics.*
import android.util.AttributeSet
import android.view.MotionEvent
import android.view.View
import kotlin.math.*

/**
 * Interactive 3D color sphere + Hue slider with magnifier + Moon/Drop/Sun mode switch.
 * Changes are pushed to NativeBridge via callback.
 */
class ColorSphereStudio @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null
) : View(context, attrs) {

    interface Listener {
        fun onColorChanged(hue: Float, saturation: Float, value: Float)
        fun onMaterialChanged(roughness: Float, metallic: Float, emission: Float, ao: Float)
        fun onLightDirChanged(x: Float, y: Float, z: Float)
    }

    var listener: Listener? = null

    // Current state
    var hue = 0.55f
        set(v) { field = v.coerceIn(0f, 1f); invalidate() }
    var saturation = 0.8f
        set(v) { field = v.coerceIn(0f, 1f); invalidate() }
    var value = 0.9f
        set(v) { field = v.coerceIn(0f, 1f); invalidate() }
    var roughness = 0.35f
    var metallic = 0.1f
    var emission = 0f
    var ao = 1f

    // 0 = Moon (AO/shadow), 1 = Drop (sat/density), 2 = Sun (emission)
    var mode = 2

    private val spherePaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val sliderPaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val thumbPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.WHITE }
    private val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.WHITE
        textSize = 28f
        textAlign = Paint.Align.CENTER
    }

    private var sphereCx = 0f
    private var sphereCy = 0f
    private var sphereR = 0f
    private var sliderY = 0f
    private var sliderLeft = 0f
    private var sliderRight = 0f

    private var draggingSphere = false
    private var draggingSlider = false
    private var magnifierActive = false

    private val hueShaderColors = IntArray(7) { i ->
        Color.HSVToColor(floatArrayOf(i * 60f, 1f, 1f))
    }

    override fun onSizeChanged(w: Int, h: Int, oldw: Int, oldh: Int) {
        super.onSizeChanged(w, h, oldw, oldh)
        sphereCx = w / 2f
        sphereCy = h * 0.32f
        sphereR = min(w, h) * 0.22f
        sliderY = h * 0.62f
        sliderLeft = w * 0.1f
        sliderRight = w * 0.9f
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)

        // Background glass
        canvas.drawColor(Color.argb(180, 12, 14, 22))

        drawSphere(canvas)
        drawHueSlider(canvas)
        drawModeButtons(canvas)
    }

    private fun drawSphere(canvas: Canvas) {
        // Soft shadow
        val shadow = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(60, 0, 0, 0)
            maskFilter = BlurMaskFilter(sphereR * 0.3f, BlurMaskFilter.Blur.NORMAL)
        }
        canvas.drawCircle(sphereCx, sphereCy + 8f, sphereR, shadow)

        // Base sphere with radial gradient approximating lighting
        val hsv = floatArrayOf(hue * 360f, saturation, value)
        val baseColor = Color.HSVToColor(hsv)
        val dark = Color.HSVToColor(floatArrayOf(hsv[0], hsv[1], hsv[2] * 0.25f))
        val shader = RadialGradient(
            sphereCx - sphereR * 0.35f,
            sphereCy - sphereR * 0.35f,
            sphereR * 1.4f,
            intArrayOf(baseColor, dark),
            floatArrayOf(0.2f, 1f),
            Shader.TileMode.CLAMP
        )
        spherePaint.shader = shader
        canvas.drawCircle(sphereCx, sphereCy, sphereR, spherePaint)
        spherePaint.shader = null

        // Specular highlight (controlled by lightDir via roughness)
        val specPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb((180 * (1f - roughness)).toInt(), 255, 255, 255)
            maskFilter = BlurMaskFilter(sphereR * 0.15f, BlurMaskFilter.Blur.NORMAL)
        }
        val hx = sphereCx - sphereR * 0.3f
        val hy = sphereCy - sphereR * 0.35f
        canvas.drawCircle(hx, hy, sphereR * 0.18f, specPaint)

        // Rim
        val rim = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 2f
            color = Color.argb(80, 255, 255, 255)
        }
        canvas.drawCircle(sphereCx, sphereCy, sphereR, rim)
    }

    private fun drawHueSlider(canvas: Canvas) {
        val h = 28f
        val rect = RectF(sliderLeft, sliderY - h / 2, sliderRight, sliderY + h / 2)

        val shader = LinearGradient(
            sliderLeft, 0f, sliderRight, 0f,
            hueShaderColors, null, Shader.TileMode.CLAMP
        )
        sliderPaint.shader = shader
        canvas.drawRoundRect(rect, 14f, 14f, sliderPaint)
        sliderPaint.shader = null

        // Thumb
        val tx = sliderLeft + hue * (sliderRight - sliderLeft)
        val thumbR = if (magnifierActive) 28f else 16f
        canvas.drawCircle(tx, sliderY, thumbR + 4f, Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(100, 0, 0, 0)
        })
        canvas.drawCircle(tx, sliderY, thumbR, thumbPaint)

        // Magnifier color preview
        if (magnifierActive) {
            val preview = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.HSVToColor(floatArrayOf(hue * 360f, 1f, 1f))
            }
            canvas.drawCircle(tx, sliderY - 50f, 22f, preview)
            canvas.drawCircle(tx, sliderY - 50f, 22f, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = 3f
                color = Color.WHITE
            })
        }
    }

    private fun drawModeButtons(canvas: Canvas) {
        val cy = height * 0.82f
        val labels = listOf("☾", "💧", "☀")
        val spacing = width / 4f
        for (i in 0..2) {
            val cx = spacing * (i + 1)
            val selected = i == mode
            val p = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = if (selected) Color.argb(220, 80, 140, 255) else Color.argb(100, 60, 60, 80)
            }
            canvas.drawCircle(cx, cy, 36f, p)
            textPaint.textSize = 32f
            canvas.drawText(labels[i], cx, cy + 12f, textPaint)
        }
    }

    override fun onTouchEvent(event: MotionEvent): Boolean {
        val x = event.x
        val y = event.y

        when (event.action) {
            MotionEvent.ACTION_DOWN -> {
                val dx = x - sphereCx
                val dy = y - sphereCy
                if (dx * dx + dy * dy <= sphereR * sphereR) {
                    draggingSphere = true
                    updateLightFromSphere(x, y)
                    return true
                }
                if (abs(y - sliderY) < 40f && x in sliderLeft..sliderRight) {
                    draggingSlider = true
                    magnifierActive = true
                    updateHue(x)
                    return true
                }
                // Mode buttons
                val cy = height * 0.82f
                val spacing = width / 4f
                for (i in 0..2) {
                    val bx = spacing * (i + 1)
                    if (abs(x - bx) < 40f && abs(y - cy) < 40f) {
                        mode = i
                        invalidate()
                        return true
                    }
                }
            }
            MotionEvent.ACTION_MOVE -> {
                if (draggingSphere) {
                    updateLightFromSphere(x, y)
                    return true
                }
                if (draggingSlider) {
                    updateHue(x)
                    return true
                }
            }
            MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                draggingSphere = false
                draggingSlider = false
                magnifierActive = false
                invalidate()
            }
        }
        return super.onTouchEvent(event)
    }

    private fun updateHue(x: Float) {
        hue = ((x - sliderLeft) / (sliderRight - sliderLeft)).coerceIn(0f, 1f)
        listener?.onColorChanged(hue, saturation, value)
        invalidate()
    }

    private fun updateLightFromSphere(x: Float, y: Float) {
        val dx = (x - sphereCx) / sphereR
        val dy = (y - sphereCy) / sphereR
        val len = sqrt(dx * dx + dy * dy).coerceAtMost(1f)
        val lx = dx
        val ly = -dy
        val lz = sqrt(1f - len * len)
        listener?.onLightDirChanged(lx, ly, lz)

        when (mode) {
            0 -> { // Moon – AO
                ao = 0.4f + (1f - len) * 0.6f
                listener?.onMaterialChanged(roughness, metallic, emission, ao)
            }
            1 -> { // Drop – saturation
                saturation = 0.3f + len * 0.7f
                listener?.onColorChanged(hue, saturation, value)
            }
            2 -> { // Sun – emission
                emission = len * 1.2f
                listener?.onMaterialChanged(roughness, metallic, emission, ao)
            }
        }
        invalidate()
    }
}
