#pragma once

#include <QObject>
#include <QSettings>
#include <QString>
#include <QStringList>
#include <QtGlobal>

// Central, persistent feature switches. A disabled feature is not scheduled by
// the native UI/scene layer; individual renderers must still honor the same bit.
class FeatureFlags final : public QObject {
    Q_OBJECT
    Q_PROPERTY(qulonglong mask READ mask NOTIFY maskChanged)

public:
    enum Feature : quint64 {
        WeatherRain    = 1ULL << 0,
        WeatherSnow    = 1ULL << 1,
        WeatherFog     = 1ULL << 2,
        WeatherAurora  = 1ULL << 3,
        AudioReactive  = 1ULL << 4,
        LiveWallpaper  = 1ULL << 5,
        SceneParticles = 1ULL << 6,
        SceneTexture   = 1ULL << 7,
        MouseParallax  = 1ULL << 8,
        AsciiPostFx    = 1ULL << 9,
        GlitchPostFx   = 1ULL << 10,
        CursorEcho     = 1ULL << 11,
        ClipboardFx    = 1ULL << 12,
        BatteryProfile = 1ULL << 13,
        AutoPause      = 1ULL << 14,
        DesktopWidgets = 1ULL << 15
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
