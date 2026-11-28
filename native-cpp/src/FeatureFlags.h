#pragma once

#include <QObject>
#include <QSettings>
#include <QString>
#include <QStringList>
#include <QtGlobal>

// Stable 64-bit feature registry. Existing bit positions 0..15 are persisted
// and must never be reordered; later modules consume the remaining bits.
class FeatureFlags final : public QObject {
    Q_OBJECT
    Q_PROPERTY(qulonglong mask READ mask NOTIFY maskChanged)

public:
    enum Feature : quint64 {
        WeatherRain          = 1ULL << 0,
        WeatherSnow          = 1ULL << 1,
        WeatherFog           = 1ULL << 2,
        WeatherAurora        = 1ULL << 3,
        AudioReactive        = 1ULL << 4,
        LiveWallpaper        = 1ULL << 5,
        SceneParticles       = 1ULL << 6,
        SceneTexture         = 1ULL << 7,
        MouseParallax        = 1ULL << 8,
        AsciiPostFx          = 1ULL << 9,
        GlitchPostFx         = 1ULL << 10,
        CursorEcho           = 1ULL << 11,
        ClipboardFx          = 1ULL << 12,
        BatteryProfile       = 1ULL << 13,
        AutoPause            = 1ULL << 14,
        DesktopWidgets       = 1ULL << 15,
        WeatherStorm         = 1ULL << 16,
        WeatherClouds        = 1ULL << 17,
        AudioLoopback         = 1ULL << 18,
        AudioMicrophone       = 1ULL << 19,
        WallpaperRestore      = 1ULL << 20,
        WallpaperMultiMonitor = 1ULL << 21,
        SceneOcean            = 1ULL << 22,
        ScenePlanet           = 1ULL << 23,
        SceneBlackHole        = 1ULL << 24,
        SceneNeuroTunnel      = 1ULL << 25,
        SceneAsteroids        = 1ULL << 26,
        ComputeParticles      = 1ULL << 27,
        GravityCursor         = 1ULL << 28,
        WindowGravity         = 1ULL << 29,
        XRayPostFx            = 1ULL << 30,
        CrtPostFx             = 1ULL << 31,
        RipplePostFx          = 1ULL << 32,
        BloomPostFx           = 1ULL << 33,
        KawaseBlur            = 1ULL << 34,
        GodRays               = 1ULL << 35,
        Vignette               = 1ULL << 36,
        ChromaticAberration   = 1ULL << 37,
        CustomShader          = 1ULL << 38,
        ShaderCache           = 1ULL << 39,
        WidgetClock           = 1ULL << 40,
        WidgetCalendar        = 1ULL << 41,
        WidgetSystemMonitor   = 1ULL << 42,
        WidgetMusic           = 1ULL << 43,
        WidgetQuote           = 1ULL << 44,
        WidgetPomodoro        = 1ULL << 45,
        HardwareMonitor       = 1ULL << 46,
        CpuMonitor            = 1ULL << 47,
        GpuMonitor            = 1ULL << 48,
        RamMonitor            = 1ULL << 49,
        NetworkMonitor        = 1ULL << 50,
        DiskMonitor           = 1ULL << 51,
        GameDetection         = 1ULL << 52,
        FullscreenPause       = 1ULL << 53,
        LockScreenPause       = 1ULL << 54,
        ColorStudio           = 1ULL << 55,
        MaterialEditor        = 1ULL << 56,
        PresetManager         = 1ULL << 57,
        UndoRedo              = 1ULL << 58,
        VideoCapture          = 1ULL << 59,
        GifCapture            = 1ULL << 60,
        SafeMode              = 1ULL << 61,
        OfflineMode           = 1ULL << 62,
        DesktopIconMask       = 1ULL << 63
    };
    Q_ENUM(Feature)

    explicit FeatureFlags(QObject *parent = nullptr);
    qulonglong mask() const;

    Q_INVOKABLE bool isEnabled(const QString &name) const;
    Q_INVOKABLE void setEnabled(const QString &name, bool enabled);
    Q_INVOKABLE QStringList availableFeatures() const;

signals:
    void maskChanged();
    void featureToggled(const QString &name, bool enabled);

private:
    static quint64 bitForName(const QString &name);
    QSettings m_settings;
    quint64 m_mask = 0;
};
