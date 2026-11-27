package com.codewall.bridge

import android.view.Surface
import java.nio.ByteBuffer
import java.nio.ByteOrder

object NativeBridge {

    init {
        System.loadLibrary("codewall_engine")
    }

    external fun nativeInit(surface: Surface, width: Int, height: Int): Long
    external fun nativeDestroy(handle: Long)
    external fun nativeResize(handle: Long, width: Int, height: Int)
    external fun nativeDrawFrame(handle: Long)
    external fun nativeSetVisible(handle: Long, visible: Boolean)
    external fun nativeSetConfig(handle: Long, configBytes: ByteArray)
    external fun nativeSetPerformanceProfile(handle: Long, profile: Int)

    // Helper: pack EngineConfig into little-endian byte array matching C++ layout
    fun packConfig(
        featureFlags: Long,
        time: Float,
        deltaTime: Float,
        targetFps: Int,
        renderScale: Float,
        camRadius: Float,
        camSpeed: Float,
        camFov: Float,
        camOrbitAngle: Float,
        camPitch: Float,
        camYaw: Float,
        hue: Float,
        saturation: Float,
        value: Float,
        roughness: Float,
        metallic: Float,
        emission: Float,
        ao: Float,
        lightDir: FloatArray,
        lightColor: FloatArray,
        lightIntensity: Float,
        asciiCellSize: Int,
        asciiCharset: Int,
        asciiOpacity: Float,
        asciiBrightness: Float,
        particleCount: Int,
        curlStrength: Float,
        particleSize: Float,
        particleSpeed: Float,
        bhMass: Float,
        bhSpin: Float,
        diskIntensity: Float,
        diskRadius: Float,
        glitchStrength: Float,
        crtCurvature: Float,
        crtScanline: Float,
        rippleStrength: Float,
        rippleCenterX: Float,
        rippleCenterY: Float,
        rippleTime: Float,
        deviceTempC: Float,
        batteryLevel: Float,
        isVisible: Boolean,
        isInteractive: Boolean,
        isCharging: Boolean,
        performanceProfile: Int,
        gyroX: Float,
        gyroY: Float,
        gyroZ: Float,
        audioBass: Float,
        audioMid: Float,
        audioHigh: Float
    ): ByteArray {
        val buffer = ByteBuffer.allocate(256).order(ByteOrder.LITTLE_ENDIAN)

        buffer.putLong(featureFlags)
        buffer.putFloat(time)
        buffer.putFloat(deltaTime)
        buffer.putInt(targetFps)
        buffer.putFloat(renderScale)

        buffer.putFloat(camRadius)
        buffer.putFloat(camSpeed)
        buffer.putFloat(camFov)
        buffer.putFloat(camOrbitAngle)
        buffer.putFloat(camPitch)
        buffer.putFloat(camYaw)

        buffer.putFloat(hue)
        buffer.putFloat(saturation)
        buffer.putFloat(value)
        buffer.putFloat(roughness)
        buffer.putFloat(metallic)
        buffer.putFloat(emission)
        buffer.putFloat(ao)
        buffer.putFloat(lightDir.getOrElse(0) { 0.4f })
        buffer.putFloat(lightDir.getOrElse(1) { 0.7f })
        buffer.putFloat(lightDir.getOrElse(2) { 0.5f })
        buffer.putFloat(lightColor.getOrElse(0) { 1f })
        buffer.putFloat(lightColor.getOrElse(1) { 0.98f })
        buffer.putFloat(lightColor.getOrElse(2) { 0.95f })
        buffer.putFloat(lightIntensity)

        buffer.putInt(asciiCellSize)
        buffer.putInt(asciiCharset)
        buffer.putFloat(asciiOpacity)
        buffer.putFloat(asciiBrightness)

        buffer.putInt(particleCount)
        buffer.putFloat(curlStrength)
        buffer.putFloat(particleSize)
        buffer.putFloat(particleSpeed)

        buffer.putFloat(bhMass)
        buffer.putFloat(bhSpin)
        buffer.putFloat(diskIntensity)
        buffer.putFloat(diskRadius)

        buffer.putFloat(glitchStrength)
        buffer.putFloat(crtCurvature)
        buffer.putFloat(crtScanline)

        buffer.putFloat(rippleStrength)
        buffer.putFloat(rippleCenterX)
        buffer.putFloat(rippleCenterY)
        buffer.putFloat(rippleTime)

        buffer.putFloat(deviceTempC)
        buffer.putFloat(batteryLevel)
        buffer.put(if (isVisible) 1 else 0)
        buffer.put(if (isInteractive) 1 else 0)
        buffer.put(if (isCharging) 1 else 0)
        buffer.put(0) // padding
        buffer.putInt(performanceProfile)

        buffer.putFloat(gyroX)
        buffer.putFloat(gyroY)
        buffer.putFloat(gyroZ)

        buffer.putFloat(audioBass)
        buffer.putFloat(audioMid)
        buffer.putFloat(audioHigh)

        val result = ByteArray(buffer.position())
        buffer.rewind()
        buffer.get(result)
        return result
    }
}
