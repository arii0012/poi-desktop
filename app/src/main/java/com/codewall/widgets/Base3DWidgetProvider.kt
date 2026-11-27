package com.codewall.widgets

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import android.widget.RemoteViews
import com.codewall.R
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Base class for all 3D-styled home-screen widgets.
 * Renders text (clock / date / custom) into a bitmap that looks like
 * it was produced by the native engine (soft glow, glass, depth).
 */
abstract class Base3DWidgetProvider : AppWidgetProvider() {

    abstract val layoutId: Int
    abstract val imageViewId: Int
    abstract val defaultText: String

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (id in appWidgetIds) {
            updateWidget(context, appWidgetManager, id)
        }
    }

    protected open fun updateWidget(
        context: Context,
        manager: AppWidgetManager,
        widgetId: Int
    ) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val style = loadStyle(prefs, widgetId)
        val text = buildText(context, style)

        val bitmap = renderTextToBitmap(text, style)
        val views = RemoteViews(context.packageName, layoutId)
        views.setImageViewBitmap(imageViewId, bitmap)
        manager.updateAppWidget(widgetId, views)
    }

    protected open fun buildText(context: Context, style: WidgetStyle): String {
        return when (style.contentType) {
            ContentType.CLOCK -> SimpleDateFormat("HH:mm", Locale.getDefault()).format(Date())
            ContentType.DATE -> SimpleDateFormat("EEE, d MMM", Locale.getDefault()).format(Date())
            ContentType.CUSTOM -> style.customText.ifEmpty { defaultText }
        }
    }

    private fun renderTextToBitmap(text: String, style: WidgetStyle): Bitmap {
        val w = style.widthPx
        val h = style.heightPx
        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)

        // Transparent background
        canvas.drawColor(Color.TRANSPARENT)

        // Soft glow under text
        val glow = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = style.glowColor
            textSize = style.textSizePx
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            textAlign = Paint.Align.CENTER
            maskFilter = android.graphics.BlurMaskFilter(
                style.glowRadius, android.graphics.BlurMaskFilter.Blur.NORMAL
            )
        }

        // Main text
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = style.textColor
            textSize = style.textSizePx
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            textAlign = Paint.Align.CENTER
            isFakeBoldText = true
        }

        val x = w / 2f
        val y = h / 2f - (paint.descent() + paint.ascent()) / 2f

        // Draw glow layers
        canvas.drawText(text, x, y, glow)
        // Main text
        canvas.drawText(text, x, y, paint)

        // Optional glass underline
        if (style.showUnderline) {
            val linePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.argb(120, 180, 210, 255)
                strokeWidth = 3f
            }
            val tw = paint.measureText(text)
            canvas.drawLine(x - tw / 2f, y + 12f, x + tw / 2f, y + 12f, linePaint)
        }

        return bmp
    }

    companion object {
        const val PREFS = "codewall_widgets"

        fun loadStyle(prefs: SharedPreferences, widgetId: Int): WidgetStyle {
            val p = "w_$widgetId"
            return WidgetStyle(
                contentType = ContentType.values().getOrElse(
                    prefs.getInt("${p}_type", 0)
                ) { ContentType.CLOCK },
                customText = prefs.getString("${p}_text", "") ?: "",
                textColor = prefs.getInt("${p}_color", Color.WHITE),
                glowColor = prefs.getInt("${p}_glow", Color.argb(180, 80, 140, 255)),
                glowRadius = prefs.getFloat("${p}_glow_r", 12f),
                textSizePx = prefs.getFloat("${p}_size", 72f),
                widthPx = prefs.getInt("${p}_w", 480),
                heightPx = prefs.getInt("${p}_h", 180),
                showUnderline = prefs.getBoolean("${p}_underline", true)
            )
        }

        fun saveStyle(prefs: SharedPreferences, widgetId: Int, style: WidgetStyle) {
            val p = "w_$widgetId"
            prefs.edit()
                .putInt("${p}_type", style.contentType.ordinal)
                .putString("${p}_text", style.customText)
                .putInt("${p}_color", style.textColor)
                .putInt("${p}_glow", style.glowColor)
                .putFloat("${p}_glow_r", style.glowRadius)
                .putFloat("${p}_size", style.textSizePx)
                .putInt("${p}_w", style.widthPx)
                .putInt("${p}_h", style.heightPx)
                .putBoolean("${p}_underline", style.showUnderline)
                .apply()
        }
    }
}

enum class ContentType { CLOCK, DATE, CUSTOM }

data class WidgetStyle(
    val contentType: ContentType = ContentType.CLOCK,
    val customText: String = "",
    val textColor: Int = Color.WHITE,
    val glowColor: Int = Color.argb(180, 80, 140, 255),
    val glowRadius: Float = 12f,
    val textSizePx: Float = 72f,
    val widthPx: Int = 480,
    val heightPx: Int = 180,
    val showUnderline: Boolean = true
)
