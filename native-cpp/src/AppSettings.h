#pragma once
#include <QObject>
#include <QSettings>
#include <QColor>
class AppSettings final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString theme READ theme WRITE setTheme NOTIFY themeChanged)
    Q_PROPERTY(QString language READ language WRITE setLanguage NOTIFY languageChanged)
    Q_PROPERTY(QString performance READ performance WRITE setPerformance NOTIFY performanceChanged)
    Q_PROPERTY(bool weatherRain READ weatherRain WRITE setWeatherRain NOTIFY weatherRainChanged)
    Q_PROPERTY(bool weatherSnow READ weatherSnow WRITE setWeatherSnow NOTIFY weatherSnowChanged)
    Q_PROPERTY(bool weatherFog READ weatherFog WRITE setWeatherFog NOTIFY weatherFogChanged)
    Q_PROPERTY(bool weatherAurora READ weatherAurora WRITE setWeatherAurora NOTIFY weatherAuroraChanged)
    Q_PROPERTY(QColor sceneColor READ sceneColor WRITE setSceneColor NOTIFY sceneColorChanged)
public:
    explicit AppSettings(QObject *parent = nullptr);
    QString theme() const;
    void setTheme(const QString &value);
    QString language() const;
    void setLanguage(const QString &value);
    QString performance() const;
    void setPerformance(const QString &value);
    bool weatherRain() const;
    void setWeatherRain(bool value);
    bool weatherSnow() const;
    void setWeatherSnow(bool value);
    bool weatherFog() const;
    void setWeatherFog(bool value);
    bool weatherAurora() const;
    void setWeatherAurora(bool value);
    QColor sceneColor() const;
    void setSceneColor(const QColor &value);
signals:
    void themeChanged();
    void languageChanged();
    void performanceChanged();
    void weatherRainChanged();
    void weatherSnowChanged();
    void weatherFogChanged();
    void weatherAuroraChanged();
    void sceneColorChanged();
private:
    QSettings m_settings;
};
