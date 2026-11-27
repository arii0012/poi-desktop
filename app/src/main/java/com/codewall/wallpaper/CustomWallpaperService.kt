package com.codewall.wallpaper

import android.service.wallpaper.WallpaperService
import android.view.SurfaceHolder
import com.codewall.bridge.NativeBridge
import com.codewall.sensors.SensorHub
import kotlin.concurrent.thread

class CustomWallpaperService : WallpaperService() {

    override fun onCreateEngine(): Engine = CodeWallEngine()

    inner class CodeWallEngine : Engine() {

        private var nativeHandle: Long = 0L
        private var renderThread: Thread? = null
        @Volatile private var running = false
        @Volatile private var visible = false

        private lateinit var sensorHub: SensorHub

        // Current config state (updated from UI via broadcast / shared prefs later)
        private var featureFlags: Long = (
            (1L shl 2) or   // CamOrbit
            (1L shl 36)     // ScenePBRSphere
        )
        private var hue = 0.55f
        private var saturation = 0.8f
        private var value = 0.9f
        private var roughness = 0.35f
        private var metallic = 0.1f
        private var emission = 0f
        private var camRadius = 4f
        private var camSpeed = 0.3f
        private var performanceProfile = 1

        override fun onCreate(surfaceHolder: SurfaceHolder) {
            super.onCreate(surfaceHolder)
            sensorHub = SensorHub(applicationContext)
        }

        override fun onSurfaceCreated(holder: SurfaceHolder) {
            super.onSurfaceCreated(holder)
            val surface = holder.surface
            val frame = holder.surfaceFrame
            val w = frame.width().coerceAtLeast(1)
            val h = frame.height().coerceAtLeast(1)
            nativeHandle = NativeBridge.nativeInit(surface, w, h)
            startRenderLoop()
        }

        override fun onSurfaceChanged(holder: SurfaceHolder, format: Int, width: Int, height: Int) {
            super.onSurfaceChanged(holder, format, width, height)
            if (nativeHandle != 0L) {
                NativeBridge.nativeResize(nativeHandle, width, height)
            }
        }

        override fun onSurfaceDestroyed(holder: SurfaceHolder) {
            stopRenderLoop()
            if (nativeHandle != 0L) {
                NativeBridge.nativeDestroy(nativeHandle)
                nativeHandle = 0L
            }
            super.onSurfaceDestroyed(holder)
        }

        override fun onVisibilityChanged(visible: Boolean) {
            super.onVisibilityChanged(visible)
            this.visible = visible
            if (nativeHandle != 0L) {
                NativeBridge.nativeSetVisible(nativeHandle, visible)
            }
            if (visible) {
                sensorHub.startGyro()
                sensorHub.startAudio()
                startRenderLoop()
            } else {
                // Zero-Drain: stop everything
                stopRenderLoop()
                sensorHub.stopGyro()
                sensorHub.stopAudio()
            }
        }

        override fun onDestroy() {
            stopRenderLoop()
            sensorHub.release()
            if (nativeHandle != 0L) {
                NativeBridge.nativeDestroy(nativeHandle)
                nativeHandle = 0L
            }
            super.onDestroy()
        }

        private fun startRenderLoop() {
            if (running) return
            running = true
            renderThread = thread(name = "CodeWallRender") {
                while (running) {
                    if (visible && nativeHandle != 0L) {
                        sensorHub.updateBatteryAndTemp()
                        pushConfig()
                        NativeBridge.nativeDrawFrame(nativeHandle)
                    }
                    try {
                        Thread.sleep(when (performanceProfile) {
                            0 -> 33L   // 30 fps
                            2 -> 8L    // ~120 fps
                            else -> 16L // 60 fps
                        })
                    } catch (_: InterruptedException) {
                        break
                    }
                }
            }
        }

        private fun stopRenderLoop() {
            running = false
            renderThread?.interrupt()
            renderThread = null
        }

        private fun pushConfig() {
            val bytes = NativeBridge.packConfig(
                featureFlags = featureFlags,
                time = 0f,
                deltaTime = 0.016f,
                targetFps = when (performanceProfile) { 0 -> 30; 2 -> 120; else -> 60 },
                renderScale = 1f,
                camRadius = camRadius,
                camSpeed = camSpeed,
                camFov = 45f,
                camOrbitAngle = 0f,
                camPitch = 0.15f,
                camYaw = 0f,
                hue = hue,
                saturation = saturation,
                value = value,
                roughness = roughness,
                metallic = metallic,
                emission = emission,
                ao = 1f,
                lightDir = floatArrayOf(0.4f, 0.7f, 0.5f),
                lightColor = floatArrayOf(1f, 0.98f, 0.95f),
                lightIntensity = 1.5f,
                asciiCellSize = 8,
                asciiCharset = 0,
                asciiOpacity = 1f,
                asciiBrightness = 1f,
                particleCount = 20000,
                curlStrength = 1.2f,
                particleSize = 1.5f,
                particleSpeed = 0.8f,
                bhMass = 1f,
                bhSpin = 0.7f,
                diskIntensity = 1.5f,
                diskRadius = 2.8f,
                glitchStrength = 0f,
                crtCurvature = 0.15f,
                crtScanline = 0.35f,
                rippleStrength = 0f,
                rippleCenterX = 0.5f,
                rippleCenterY = 0.5f,
                rippleTime = 0f,
                deviceTempC = sensorHub.deviceTempC,
                batteryLevel = sensorHub.batteryLevel,
                isVisible = visible,
                isInteractive = true,
                isCharging = sensorHub.isCharging,
                performanceProfile = performanceProfile,
                gyroX = sensorHub.gyroX,
                gyroY = sensorHub.gyroY,
                gyroZ = sensorHub.gyroZ,
                audioBass = sensorHub.audioBass,
                audioMid = sensorHub.audioMid,
                audioHigh = sensorHub.audioHigh
            )
            NativeBridge.nativeSetConfig(nativeHandle, bytes)
        }
    }
}
