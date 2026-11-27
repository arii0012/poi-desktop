package com.codewall.ui

import android.app.Dialog
import android.content.Context
import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView

/**
 * Compact glass-style help dialog that appears when user presses "?".
 * In a full implementation this hosts a small GLSurfaceView with the
 * corresponding effect preview. Here we provide the UI shell + description.
 */
class PreviewHelpDialog(
    context: Context,
    private val featureId: String
) : Dialog(context) {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        window?.apply {
            setBackgroundDrawable(ColorDrawable(Color.TRANSPARENT))
            setLayout(
                (context.resources.displayMetrics.widthPixels * 0.85f).toInt(),
                WindowManager.LayoutParams.WRAP_CONTENT
            )
            setGravity(Gravity.CENTER)
        }

        val root = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(48, 48, 48, 48)
            setBackgroundColor(Color.argb(220, 16, 18, 32))
        }

        val title = TextView(context).apply {
            text = titleFor(featureId)
            textSize = 20f
            setTextColor(Color.WHITE)
            setPadding(0, 0, 0, 24)
        }

        val body = TextView(context).apply {
            text = descriptionFor(featureId)
            textSize = 15f
            setTextColor(Color.argb(220, 200, 210, 230))
            setPadding(0, 0, 0, 32)
        }

        val close = TextView(context).apply {
            text = "Close"
            textSize = 16f
            setTextColor(Color.argb(255, 100, 160, 255))
            setPadding(0, 16, 0, 0)
            setOnClickListener { dismiss() }
        }

        root.addView(title)
        root.addView(body)
        root.addView(close)
        setContentView(root)
    }

    private fun titleFor(id: String): String = when (id) {
        "cam_orbit" -> "Camera · Orbit"
        "cam_levitation" -> "Camera · Levitation"
        "cam_breathing" -> "Camera · Breathing"
        "post_ascii" -> "Post · ASCII Filter"
        "post_glitch" -> "Post · Glitch"
        "scene_blackhole" -> "Scene · Black Hole"
        "scene_particles" -> "Scene · Curl Particles"
        "color_studio" -> "Color Studio"
        "perf" -> "Performance Profiles"
        else -> "Help"
    }

    private fun descriptionFor(id: String): String = when (id) {
        "cam_orbit" -> "Camera continuously orbits around the center of the scene. Adjust radius and speed with the sliders. Perfect for showcasing a single 3D object."
        "cam_levitation" -> "Gentle sinusoidal floating on all three axes. Creates a calm, living feel without spinning the model."
        "cam_breathing" -> "FOV and distance pulse rhythmically, as if the scene is breathing. Ideal for meditative wallpapers."
        "post_ascii" -> "Two-pass effect: scene is rendered to texture, then replaced by characters from a font atlas according to luminance of each cell."
        "post_glitch" -> "Chromatic aberration + horizontal tears. Can be triggered by timer, tap or shake."
        "scene_blackhole" -> "Raymarched Schwarzschild-like black hole with gravitational lensing and animated accretion disk."
        "scene_particles" -> "Tens of thousands of points driven by Curl Noise. No collisions, smooth vortical motion."
        "color_studio" -> "Drag on the sphere to move the light and change material parameters. Hue slider with magnifier for precise color picking."
        "perf" -> "Eco 30 / Balance 60 / Ultra 120 FPS + Auto mode that watches temperature and battery."
        else -> "Interactive preview of this module."
    }
}
