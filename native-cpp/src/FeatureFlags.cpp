#include "FeatureFlags.h"

#include <QHash>

namespace {
constexpr quint64 DefaultMask =
    FeatureFlags::WeatherRain |
    FeatureFlags::WeatherSnow |
    FeatureFlags::WeatherFog |
    FeatureFlags::WeatherAurora |
    FeatureFlags::AudioReactive |
    FeatureFlags::LiveWallpaper |
    FeatureFlags::SceneParticles |
    FeatureFlags::SceneTexture;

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
        {"desktop-widgets", FeatureFlags::DesktopWidgets}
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
    emit maskChanged();
    emit featureToggled(name, enabled);
}

QStringList FeatureFlags::availableFeatures() const {
    return featureMap().keys();
}
