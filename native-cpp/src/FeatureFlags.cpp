#include "FeatureFlags.h"

#include <QHash>
#include <QVariant>

namespace {
constexpr quint64 DefaultMask =
    FeatureFlags::WeatherRain |
    FeatureFlags::WeatherSnow |
    FeatureFlags::WeatherFog |
    FeatureFlags::WeatherAurora |
    FeatureFlags::AudioReactive |
    FeatureFlags::LiveWallpaper |
    FeatureFlags::SceneParticles |
    FeatureFlags::SceneTexture |
    FeatureFlags::AutoPause |
    FeatureFlags::FullscreenPause |
    FeatureFlags::BatteryProfile |
    FeatureFlags::WidgetMusic |
    FeatureFlags::WidgetClock |
    FeatureFlags::WidgetCalendar |
    FeatureFlags::WidgetSystemMonitor |
    FeatureFlags::WidgetQuote |
    FeatureFlags::WidgetPomodoro |
    FeatureFlags::UndoRedo |
    FeatureFlags::SceneOcean |
    FeatureFlags::ScenePlanet |
    FeatureFlags::SceneBlackHole |
    FeatureFlags::SceneNeuroTunnel |
    FeatureFlags::SceneAsteroids |
    FeatureFlags::VideoCapture;

const QHash<QString, quint64> &featureMap() {
    static const QHash<QString, quint64> map{
        {"weather-rain", FeatureFlags::WeatherRain},
        {"weather-snow", FeatureFlags::WeatherSnow},
        {"weather-fog", FeatureFlags::WeatherFog},
        {"weather-aurora", FeatureFlags::WeatherAurora},
        {"audio-reactive", FeatureFlags::AudioReactive},
        {"live-wallpaper", FeatureFlags::LiveWallpaper},
        {"scene-particles", FeatureFlags::SceneParticles},
        {"scene-texture", FeatureFlags::SceneTexture},
        {"mouse-parallax", FeatureFlags::MouseParallax},
        {"ascii-post-fx", FeatureFlags::AsciiPostFx},
        {"glitch-post-fx", FeatureFlags::GlitchPostFx},
        {"cursor-echo", FeatureFlags::CursorEcho},
        {"clipboard-fx", FeatureFlags::ClipboardFx},
        {"battery-profile", FeatureFlags::BatteryProfile},
        {"auto-pause", FeatureFlags::AutoPause},
        {"desktop-widgets", FeatureFlags::DesktopWidgets},
        {"weather-storm", FeatureFlags::WeatherStorm},
        {"weather-clouds", FeatureFlags::WeatherClouds},
        {"audio-loopback", FeatureFlags::AudioLoopback},
        {"audio-microphone", FeatureFlags::AudioMicrophone},
        {"wallpaper-restore", FeatureFlags::WallpaperRestore},
        {"wallpaper-multi-monitor", FeatureFlags::WallpaperMultiMonitor},
        {"scene-ocean", FeatureFlags::SceneOcean},
        {"scene-planet", FeatureFlags::ScenePlanet},
        {"scene-black-hole", FeatureFlags::SceneBlackHole},
        {"scene-neuro-tunnel", FeatureFlags::SceneNeuroTunnel},
        {"scene-asteroids", FeatureFlags::SceneAsteroids},
        {"compute-particles", FeatureFlags::ComputeParticles},
        {"gravity-cursor", FeatureFlags::GravityCursor},
        {"window-gravity", FeatureFlags::WindowGravity},
        {"xray-post-fx", FeatureFlags::XRayPostFx},
        {"crt-post-fx", FeatureFlags::CrtPostFx},
        {"ripple-post-fx", FeatureFlags::RipplePostFx},
        {"bloom-post-fx", FeatureFlags::BloomPostFx},
        {"kawase-blur", FeatureFlags::KawaseBlur},
        {"god-rays", FeatureFlags::GodRays},
        {"vignette", FeatureFlags::Vignette},
        {"chromatic-aberration", FeatureFlags::ChromaticAberration},
        {"custom-shader", FeatureFlags::CustomShader},
        {"shader-cache", FeatureFlags::ShaderCache},
        {"widget-clock", FeatureFlags::WidgetClock},
        {"widget-calendar", FeatureFlags::WidgetCalendar},
        {"widget-system-monitor", FeatureFlags::WidgetSystemMonitor},
        {"widget-music", FeatureFlags::WidgetMusic},
        {"widget-quote", FeatureFlags::WidgetQuote},
        {"widget-pomodoro", FeatureFlags::WidgetPomodoro},
        {"hardware-monitor", FeatureFlags::HardwareMonitor},
        {"cpu-monitor", FeatureFlags::CpuMonitor},
        {"gpu-monitor", FeatureFlags::GpuMonitor},
        {"ram-monitor", FeatureFlags::RamMonitor},
        {"network-monitor", FeatureFlags::NetworkMonitor},
        {"disk-monitor", FeatureFlags::DiskMonitor},
        {"game-detection", FeatureFlags::GameDetection},
        {"fullscreen-pause", FeatureFlags::FullscreenPause},
        {"lock-screen-pause", FeatureFlags::LockScreenPause},
        {"color-studio", FeatureFlags::ColorStudio},
        {"material-editor", FeatureFlags::MaterialEditor},
        {"preset-manager", FeatureFlags::PresetManager},
        {"undo-redo", FeatureFlags::UndoRedo},
        {"video-capture", FeatureFlags::VideoCapture},
        {"gif-capture", FeatureFlags::GifCapture},
        {"safe-mode", FeatureFlags::SafeMode},
        {"offline-mode", FeatureFlags::OfflineMode},
        {"desktop-icon-mask", FeatureFlags::DesktopIconMask}
    };
    return map;
}
}

FeatureFlags::FeatureFlags(QObject *parent)
    : QObject(parent), m_settings("CodeWall", "CodeWall3D") {
    m_mask = m_settings.value("features/mask", QVariant::fromValue<qulonglong>(DefaultMask))
                 .toULongLong();
}

qulonglong FeatureFlags::mask() const {
    return m_mask;
}

quint64 FeatureFlags::bitForName(const QString &name) {
    return featureMap().value(name, 0);
}

bool FeatureFlags::isEnabled(const QString &name) const {
    const quint64 bit = bitForName(name);
    return bit != 0 && (m_mask & bit) != 0;
}

void FeatureFlags::setEnabled(const QString &name, bool enabled) {
    const quint64 bit = bitForName(name);
    if (bit == 0)
        return;

    const bool wasEnabled = (m_mask & bit) != 0;
    if (wasEnabled == enabled)
        return;

    if (enabled)
        m_mask |= bit;
    else
        m_mask &= ~bit;

    m_settings.setValue("features/mask", QVariant::fromValue<qulonglong>(m_mask));
    m_settings.sync();
    emit maskChanged();
    emit featureToggled(name, enabled);
}

QStringList FeatureFlags::availableFeatures() const {
    QStringList names = featureMap().keys();
    names.sort();
    return names;
}
