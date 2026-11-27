#pragma once

#include <cstdint>

// Absolute modularity law.
// Every feature, post-effect, sensor reaction, camera mode and UI element
// has its own On/Off bit. If the bit is off the corresponding code path
// must not execute, allocate or touch the GPU.

enum class Feature : uint64_t {
    None                = 0ULL,

    // Camera controllers
    CamStatic           = 1ULL << 0,
    CamLevitation       = 1ULL << 1,
    CamOrbit            = 1ULL << 2,
    CamBreathing        = 1ULL << 3,
    CamPendulum         = 1ULL << 4,
    CamFreeLook         = 1ULL << 5,
    CamWave             = 1ULL << 6,
    CamGlow             = 1ULL << 7,

    // Post-process pipeline
    PostASCII           = 1ULL << 8,
    PostGlitch          = 1ULL << 9,
    PostXRay            = 1ULL << 10,
    PostCRT             = 1ULL << 11,
    PostChromatic       = 1ULL << 12,
    PostRipple          = 1ULL << 13,
    PostCyberScanner    = 1ULL << 14,
    PostIconDim         = 1ULL << 15,
    PostKawaseBlur      = 1ULL << 16,

    // Sensors & smart triggers
    SensorGyro          = 1ULL << 20,
    SensorAudio         = 1ULL << 21,
    SensorGravityFinger = 1ULL << 22,
    SensorBattery       = 1ULL << 23,
    SensorTimeWeather   = 1ULL << 24,
    SensorShake         = 1ULL << 25,
    SensorProximity     = 1ULL << 26,

    // Scene modules
    SceneBlackHole      = 1ULL << 32,
    ScenePlanetRings    = 1ULL << 33,
    SceneCurlParticles  = 1ULL << 34,
    SceneASCIIWorld     = 1ULL << 35,
    ScenePBRSphere      = 1ULL << 36,

    // Performance / power
    PerfAdaptiveFPS     = 1ULL << 48,
    PerfDynamicRes      = 1ULL << 49,
    PerfThermalGuard    = 1ULL << 50,
    PerfZeroDrain       = 1ULL << 51,
};

inline constexpr bool isEnabled(uint64_t flags, Feature f) noexcept {
    return (flags & static_cast<uint64_t>(f)) != 0;
}

inline constexpr void setFlag(uint64_t& flags, Feature f, bool on) noexcept {
    if (on) {
        flags |= static_cast<uint64_t>(f);
    } else {
        flags &= ~static_cast<uint64_t>(f);
    }
}

// Zero-copy configuration block shared between Kotlin UI and C++ engine
// via UBO / SharedMemory. Must stay 16-byte aligned.
struct EngineConfig {
    uint64_t featureFlags = 0ULL;

    // Timing
    float time          = 0.0f;
    float deltaTime     = 0.016666f;
    int   targetFps     = 60;
    float renderScale   = 1.0f;

    // Camera
    float camRadius     = 4.0f;
    float camSpeed      = 0.3f;
    float camFov        = 45.0f;
    float camOrbitAngle = 0.0f;
    float camPitch      = 0.15f;
    float camYaw        = 0.0f;

    // PBR / Color Studio sphere
    float hue           = 0.55f;
    float saturation    = 0.80f;
    float value         = 0.90f;
    float roughness     = 0.35f;
    float metallic      = 0.10f;
    float emission      = 0.00f;
    float ao            = 1.00f;
    float lightDir[3]   = { 0.40f, 0.70f, 0.50f };
    float lightColor[3] = { 1.00f, 0.98f, 0.95f };
    float lightIntensity = 1.5f;

    // ASCII post-process
    int   asciiCellSize = 8;
    int   asciiCharset  = 0;          // 0=latin 1=cyrillic 2=binary 3=hearts 4=custom
    float asciiOpacity  = 1.0f;
    float asciiBrightness = 1.0f;

    // Particles (Curl Noise)
    int   particleCount = 20000;
    float curlStrength  = 1.20f;
    float particleSize  = 1.5f;
    float particleSpeed = 0.8f;

    // Black hole
    float bhMass        = 1.00f;
    float bhSpin        = 0.70f;
    float diskIntensity = 1.50f;
    float diskRadius    = 2.80f;

    // Glitch / CRT
    float glitchStrength = 0.0f;
    float crtCurvature   = 0.15f;
    float crtScanline    = 0.35f;

    // Ripple
    float rippleStrength = 0.0f;
    float rippleCenterX  = 0.5f;
    float rippleCenterY  = 0.5f;
    float rippleTime     = 0.0f;

    // Performance / thermal / battery
    float deviceTempC   = 35.0f;
    float batteryLevel  = 1.0f;
    bool  isVisible     = true;
    bool  isInteractive = true;
    bool  isCharging    = false;
    int   performanceProfile = 1;     // 0=Eco30 1=Bal60 2=Ultra120 3=Auto

    // Gyro (filled by SensorManager)
    float gyroX = 0.0f;
    float gyroY = 0.0f;
    float gyroZ = 0.0f;

    // Audio reactive (FFT bands)
    float audioBass   = 0.0f;
    float audioMid    = 0.0f;
    float audioHigh   = 0.0f;
};

static_assert(sizeof(EngineConfig) % 16 == 0, "EngineConfig must be 16-byte aligned for UBO");
