package com.codewall.ui

import android.app.Activity
import android.os.Bundle
import android.widget.FrameLayout
import com.codewall.bridge.NativeBridge

/**
 * Full-screen studio that hosts GlassySidebar + ColorSphereStudio.
 * Color / material changes are immediately packed and sent to the engine.
 */
class StudioActivity : Activity() {

    private lateinit var sidebar: GlassySidebar
    private lateinit var colorStudio: ColorSphereStudio

    // Live config state
    private var featureFlags: Long = (1L shl 2) or (1L shl 36) // Orbit + PBR
    private var hue = 0.55f
    private var saturation = 0.8f
    private var value = 0.9f
    private var roughness = 0.35f
    private var metallic = 0.1f
    private var emission = 0f
    private var ao = 1f
    private var lightDir = floatArrayOf(0.4f, 0.7f, 0.5f)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val root = FrameLayout(this)

        colorStudio = ColorSphereStudio(this).apply {
            listener = object : ColorSphereStudio.Listener {
                override fun onColorChanged(h: Float, s: Float, v: Float) {
                    hue = h; saturation = s; value = v
                    pushConfig()
                }
                override fun onMaterialChanged(r: Float, m: Float, e: Float, a: Float) {
                    roughness = r; metallic = m; emission = e; ao = a
                    pushConfig()
                }
                override fun onLightDirChanged(x: Float, y: Float, z: Float) {
                    lightDir[0] = x; lightDir[1] = y; lightDir[2] = z
                    pushConfig()
                }
            }
        }

        sidebar = GlassySidebar(this).apply {
            listener = object : GlassySidebar.Listener {
                override fun onItemSelected(id: String) {
                    toggleFlag(id)
                    pushConfig()
                }
                override fun onHelpClicked(id: String) {
                    PreviewHelpDialog(this@StudioActivity, id).show()
                }
            }
        }

        root.addView(colorStudio, FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.MATCH_PARENT
        ))
        root.addView(sidebar, FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.MATCH_PARENT
        ))

        setContentView(root)
    }

    private fun toggleFlag(id: String) {
        val bit = when (id) {
            "cam_orbit" -> 2
            "cam_levitation" -> 1
            "cam_breathing" -> 3
            "post_ascii" -> 8
            "post_glitch" -> 9
            "scene_blackhole" -> 32
            "scene_particles" -> 34
            else -> return
        }
        val mask = 1L shl bit
        featureFlags = featureFlags xor mask
    }

    private fun pushConfig() {
        // In a full app this would update a shared singleton or send a broadcast
        // that CustomWallpaperService listens to. For now we keep the state ready.
        val bytes = NativeBridge.packConfig(
            featureFlags = featureFlags,
            time = 0f, deltaTime = 0.016f, targetFps = 60, renderScale = 1f,
            camRadius = 4f, camSpeed = 0.3f, camFov = 45f,
            camOrbitAngle = 0f, camPitch = 0.15f, camYaw = 0f,
            hue = hue, saturation = saturation, value = value,
            roughness = roughness, metallic = metallic, emission = emission, ao = ao,
            lightDir = lightDir, lightColor = floatArrayOf(1f, 0.98f, 0.95f), lightIntensity = 1.5f,
            asciiCellSize = 8, asciiCharset = 0, asciiOpacity = 1f, asciiBrightness = 1f,
            particleCount = 20000, curlStrength = 1.2f, particleSize = 1.5f, particleSpeed = 0.8f,
            bhMass = 1f, bhSpin = 0.7f, diskIntensity = 1.5f, diskRadius = 2.8f,
            glitchStrength = 0f, crtCurvature = 0.15f, crtScanline = 0.35f,
            rippleStrength = 0f, rippleCenterX = 0.5f, rippleCenterY = 0.5f, rippleTime = 0f,
            deviceTempC = 35f, batteryLevel = 1f, isVisible = true, isInteractive = true,
            isCharging = false, performanceProfile = 1,
            gyroX = 0f, gyroY = 0f, gyroZ = 0f,
            audioBass = 0f, audioMid = 0f, audioHigh = 0f
        )
        // NativeBridge.nativeSetConfig would be called if engine handle is available
    }
}
