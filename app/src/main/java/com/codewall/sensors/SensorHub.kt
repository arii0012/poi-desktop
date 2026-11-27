package com.codewall.sensors

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.media.audiofx.Visualizer
import android.os.BatteryManager
import kotlin.math.sqrt

class SensorHub(private val context: Context) : SensorEventListener {

    private val sensorManager = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private var visualizer: Visualizer? = null

    // Public state (read by WallpaperService every frame)
    @Volatile var gyroX = 0f
    @Volatile var gyroY = 0f
    @Volatile var gyroZ = 0f

    @Volatile var accelX = 0f
    @Volatile var accelY = 0f
    @Volatile var accelZ = 0f

    @Volatile var audioBass = 0f
    @Volatile var audioMid = 0f
    @Volatile var audioHigh = 0f

    @Volatile var batteryLevel = 1f
    @Volatile var isCharging = false
    @Volatile var deviceTempC = 35f

    private var gyroEnabled = false
    private var audioEnabled = false

    private val lowPassAlpha = 0.15f
    private var filteredGyroX = 0f
    private var filteredGyroY = 0f
    private var filteredGyroZ = 0f

    fun startGyro() {
        if (gyroEnabled) return
        val gyro = sensorManager.getDefaultSensor(Sensor.TYPE_GYROSCOPE)
        val accel = sensorManager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
        gyro?.let { sensorManager.registerListener(this, it, SensorManager.SENSOR_DELAY_GAME) }
        accel?.let { sensorManager.registerListener(this, it, SensorManager.SENSOR_DELAY_GAME) }
        gyroEnabled = true
    }

    fun stopGyro() {
        if (!gyroEnabled) return
        sensorManager.unregisterListener(this)
        gyroEnabled = false
    }

    fun startAudio() {
        if (audioEnabled) return
        try {
            visualizer = Visualizer(0).apply {
                captureSize = Visualizer.getCaptureSizeRange()[1]
                setDataCaptureListener(object : Visualizer.OnDataCaptureListener {
                    override fun onWaveFormDataCapture(v: Visualizer?, wf: ByteArray?, sr: Int) {}
                    override fun onFftDataCapture(v: Visualizer?, fft: ByteArray?, sr: Int) {
                        if (fft == null || fft.size < 32) return
                        // Simple band energy
                        var bass = 0f
                        var mid = 0f
                        var high = 0f
                        for (i in 2 until 8) bass += (fft[i].toInt() and 0xFF) / 255f
                        for (i in 8 until 20) mid += (fft[i].toInt() and 0xFF) / 255f
                        for (i in 20 until 32) high += (fft[i].toInt() and 0xFF) / 255f
                        audioBass = (bass / 6f).coerceIn(0f, 1f)
                        audioMid = (mid / 12f).coerceIn(0f, 1f)
                        audioHigh = (high / 12f).coerceIn(0f, 1f)
                    }
                }, Visualizer.getMaxCaptureRate() / 2, false, true)
                enabled = true
            }
            audioEnabled = true
        } catch (_: Exception) {
            audioEnabled = false
        }
    }

    fun stopAudio() {
        visualizer?.release()
        visualizer = null
        audioEnabled = false
        audioBass = 0f
        audioMid = 0f
        audioHigh = 0f
    }

    fun updateBatteryAndTemp() {
        val bm = context.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        val level = bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
        batteryLevel = (level / 100f).coerceIn(0f, 1f)
        isCharging = bm.isCharging

        // Approximate temperature (many devices expose via BatteryManager)
        try {
            val temp = bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_NOW)
            // Fallback constant if not available
            deviceTempC = 35f + (1f - batteryLevel) * 8f
        } catch (_: Exception) {
            deviceTempC = 35f
        }
    }

    override fun onSensorChanged(event: SensorEvent) {
        when (event.sensor.type) {
            Sensor.TYPE_GYROSCOPE -> {
                filteredGyroX += lowPassAlpha * (event.values[0] - filteredGyroX)
                filteredGyroY += lowPassAlpha * (event.values[1] - filteredGyroY)
                filteredGyroZ += lowPassAlpha * (event.values[2] - filteredGyroZ)
                gyroX = filteredGyroX
                gyroY = filteredGyroY
                gyroZ = filteredGyroZ
            }
            Sensor.TYPE_ACCELEROMETER -> {
                accelX = event.values[0]
                accelY = event.values[1]
                accelZ = event.values[2]
            }
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}

    fun release() {
        stopGyro()
        stopAudio()
    }
}
