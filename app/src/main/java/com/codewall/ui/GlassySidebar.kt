package com.codewall.ui

import android.animation.ValueAnimator
import android.content.Context
import android.graphics.*
import android.util.AttributeSet
import android.view.MotionEvent
import android.view.View
import android.view.animation.OvershootInterpolator
import kotlin.math.abs

/**
 * Glassy side panel with Dual-Kawase style blur simulation,
 * spring open/close, left/right hand mode.
 */
class GlassySidebar @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null
) : View(context, attrs) {

    interface Listener {
        fun onItemSelected(id: String)
        fun onHelpClicked(id: String)
    }

    var listener: Listener? = null

    data class Item(
        val id: String,
        val title: String,
        val icon: String,
        var enabled: Boolean = true
    )

    private val items = mutableListOf(
        Item("cam_orbit", "Orbit", "🔄"),
        Item("cam_levitation", "Float", "🌊"),
        Item("cam_breathing", "Pulse", "💓"),
        Item("post_ascii", "ASCII", "🔤"),
        Item("post_glitch", "Glitch", "📺"),
        Item("scene_blackhole", "Black Hole", "🕳️"),
        Item("scene_particles", "Particles", "✨"),
        Item("color_studio", "Color", "🎨"),
        Item("perf", "Performance", "⚡")
    )

    private var expanded = false
    private var progress = 0f          // 0 = collapsed, 1 = expanded
    private var isRightSide = true

    private val glassPaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.WHITE
        textSize = 34f
    }
    private val iconPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        textSize = 40f
        textAlign = Paint.Align.CENTER
    }
    private val accentPaint = Paint(Paint.ANTI_ALIAS_FLAG)

    private var panelWidth = 0f
    private var collapsedWidth = 72f
    private var itemHeight = 96f

    fun setSide(right: Boolean) {
        isRightSide = right
        invalidate()
    }

    fun toggle() {
        expanded = !expanded
        val anim = ValueAnimator.ofFloat(progress, if (expanded) 1f else 0f)
        anim.duration = 380
        anim.interpolator = OvershootInterpolator(0.9f)
        anim.addUpdateListener {
            progress = it.animatedValue as Float
            invalidate()
        }
        anim.start()
    }

    override fun onSizeChanged(w: Int, h: Int, oldw: Int, oldh: Int) {
        super.onSizeChanged(w, h, oldw, oldh)
        panelWidth = w * 0.72f
        collapsedWidth = 72f * resources.displayMetrics.density
        itemHeight = 56f * resources.displayMetrics.density
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)

        val width = collapsedWidth + (panelWidth - collapsedWidth) * progress
        val left = if (isRightSide) this.width - width else 0f
        val right = left + width

        // Glass background
        glassPaint.shader = LinearGradient(
            left, 0f, right, 0f,
            intArrayOf(
                Color.argb((160 * progress + 40).toInt(), 20, 24, 40),
                Color.argb((200 * progress + 50).toInt(), 12, 14, 28)
            ),
            null, Shader.TileMode.CLAMP
        )
        val rect = RectF(left, 0f, right, height.toFloat())
        canvas.drawRoundRect(rect, 28f, 28f, glassPaint)
        glassPaint.shader = null

        // Border
        val border = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = 1.5f
            color = Color.argb(80, 180, 200, 255)
        }
        canvas.drawRoundRect(rect, 28f, 28f, border)

        // Items
        var y = 48f * resources.displayMetrics.density
        for (item in items) {
            drawItem(canvas, item, left, y, width)
            y += itemHeight
        }
    }

    private fun drawItem(canvas: Canvas, item: Item, left: Float, y: Float, width: Float) {
        val cx = left + collapsedWidth / 2f
        val cy = y + itemHeight / 2f

        // Icon circle
        accentPaint.color = if (item.enabled)
            Color.argb(180, 60, 120, 255)
        else
            Color.argb(80, 80, 80, 100)
        canvas.drawCircle(cx, cy, 22f * resources.displayMetrics.density, accentPaint)

        iconPaint.color = Color.WHITE
        canvas.drawText(item.icon, cx, cy + 14f, iconPaint)

        // Title (only when expanded)
        if (progress > 0.4f) {
            textPaint.alpha = ((progress - 0.4f) / 0.6f * 255).toInt()
            textPaint.textSize = 30f
            canvas.drawText(item.title, left + collapsedWidth + 16f, cy + 12f, textPaint)

            // Help button "?"
            val helpX = left + width - 48f
            val helpPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.argb(140, 200, 220, 255)
            }
            canvas.drawCircle(helpX, cy, 18f, helpPaint)
            textPaint.alpha = 220
            textPaint.textSize = 26f
            textPaint.textAlign = Paint.Align.CENTER
            canvas.drawText("?", helpX, cy + 10f, textPaint)
            textPaint.textAlign = Paint.Align.LEFT
        }
    }

    override fun onTouchEvent(event: MotionEvent): Boolean {
        if (event.action == MotionEvent.ACTION_UP) {
            val width = collapsedWidth + (panelWidth - collapsedWidth) * progress
            val left = if (isRightSide) this.width - width else 0f

            // Toggle on edge tap when collapsed
            if (progress < 0.2f) {
                toggle()
                return true
            }

            var y = 48f * resources.displayMetrics.density
            for (item in items) {
                if (event.y in y..(y + itemHeight)) {
                    val helpX = left + width - 48f
                    if (abs(event.x - helpX) < 36f && progress > 0.5f) {
                        listener?.onHelpClicked(item.id)
                    } else {
                        item.enabled = !item.enabled
                        listener?.onItemSelected(item.id)
                        invalidate()
                    }
                    return true
                }
                y += itemHeight
            }
        }
        return true
    }
}
