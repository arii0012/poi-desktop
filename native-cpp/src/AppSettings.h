#pragma once
#include <QObject>
#include <QSettings>
#include <QColor>
#include <QVariantList>
#include <QString>
#include <QStringList>
#include <QVariantMap>
#include <QTimer>
#include <QList>
class AppSettings final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString theme READ theme WRITE setTheme NOTIFY themeChanged)
    Q_PROPERTY(QColor accentColor READ accentColor WRITE setAccentColor NOTIFY appearanceChanged)
    Q_PROPERTY(double surfaceOpacity READ surfaceOpacity WRITE setSurfaceOpacity NOTIFY appearanceChanged)
    Q_PROPERTY(int cornerRadius READ cornerRadius WRITE setCornerRadius NOTIFY appearanceChanged)
    Q_PROPERTY(double interfaceScale READ interfaceScale WRITE setInterfaceScale NOTIFY appearanceChanged)
    Q_PROPERTY(QString uiDensity READ uiDensity WRITE setUiDensity NOTIFY appearanceChanged)
    Q_PROPERTY(QString cardStyle READ cardStyle WRITE setCardStyle NOTIFY appearanceChanged)
    Q_PROPERTY(QString navigationStyle READ navigationStyle WRITE setNavigationStyle NOTIFY appearanceChanged)
    Q_PROPERTY(bool pixelModelMode READ pixelModelMode WRITE setPixelModelMode NOTIFY appearanceChanged)
    Q_PROPERTY(double modelScale READ modelScale WRITE setModelScale NOTIFY appearanceChanged)
    Q_PROPERTY(double modelRotationSpeed READ modelRotationSpeed WRITE setModelRotationSpeed NOTIFY appearanceChanged)
    Q_PROPERTY(double modelLightIntensity READ modelLightIntensity WRITE setModelLightIntensity NOTIFY appearanceChanged)
    Q_PROPERTY(QString customModelUrl READ customModelUrl NOTIFY appearanceChanged)
    Q_PROPERTY(QVariantMap modelViewerSettings READ modelViewerSettings WRITE setModelViewerSettings NOTIFY appearanceChanged)
    Q_PROPERTY(QString currentScene READ currentScene WRITE setCurrentScene NOTIFY currentSceneChanged)
    Q_PROPERTY(QString language READ language WRITE setLanguage NOTIFY languageChanged)
    Q_PROPERTY(QString performance READ performance WRITE setPerformance NOTIFY performanceChanged)
    Q_PROPERTY(bool weatherRain READ weatherRain WRITE setWeatherRain NOTIFY weatherRainChanged)
    Q_PROPERTY(bool weatherSnow READ weatherSnow WRITE setWeatherSnow NOTIFY weatherSnowChanged)
    Q_PROPERTY(bool weatherFog READ weatherFog WRITE setWeatherFog NOTIFY weatherFogChanged)
    Q_PROPERTY(bool weatherAurora READ weatherAurora WRITE setWeatherAurora NOTIFY weatherAuroraChanged)
    Q_PROPERTY(QColor sceneColor READ sceneColor WRITE setSceneColor NOTIFY sceneColorChanged)
    Q_PROPERTY(QVariantList userPresets READ userPresets NOTIFY userPresetsChanged)
    Q_PROPERTY(QStringList favoriteScenes READ favoriteScenes NOTIFY favoritesChanged)
    Q_PROPERTY(QStringList widgetOrder READ widgetOrder NOTIFY widgetLayoutChanged)
    Q_PROPERTY(double sceneMetalness READ sceneMetalness WRITE setSceneMetalness NOTIFY sceneMetalnessChanged)
    Q_PROPERTY(double sceneRoughness READ sceneRoughness WRITE setSceneRoughness NOTIFY sceneRoughnessChanged)
    Q_PROPERTY(bool postGlowEnabled READ postGlowEnabled WRITE setPostGlowEnabled NOTIFY postProcessingChanged)
    Q_PROPERTY(bool postVignetteEnabled READ postVignetteEnabled WRITE setPostVignetteEnabled NOTIFY postProcessingChanged)
    Q_PROPERTY(bool postColorAdjustmentsEnabled READ postColorAdjustmentsEnabled WRITE setPostColorAdjustmentsEnabled NOTIFY postProcessingChanged)
    Q_PROPERTY(bool postCrtEnabled READ postCrtEnabled WRITE setPostCrtEnabled NOTIFY postProcessingChanged)
    Q_PROPERTY(bool postGlitchEnabled READ postGlitchEnabled WRITE setPostGlitchEnabled NOTIFY postProcessingChanged)
    Q_PROPERTY(QVariantMap backgroundEffects READ backgroundEffects NOTIFY backgroundEffectsChanged)
    Q_PROPERTY(double backgroundEffectsIntensity READ backgroundEffectsIntensity WRITE setBackgroundEffectsIntensity NOTIFY backgroundEffectsChanged)
    Q_PROPERTY(double postGlitchIntensity READ postGlitchIntensity WRITE setPostGlitchIntensity NOTIFY postProcessingChanged)
    Q_PROPERTY(double postGlowIntensity READ postGlowIntensity WRITE setPostGlowIntensity NOTIFY postProcessingChanged)
    Q_PROPERTY(double postVignetteStrength READ postVignetteStrength WRITE setPostVignetteStrength NOTIFY postProcessingChanged)
    Q_PROPERTY(QString sceneTextureUrl READ sceneTextureUrl NOTIFY sceneTextureChanged)
    Q_PROPERTY(QString environmentMapUrl READ environmentMapUrl NOTIFY environmentMapChanged)
    Q_PROPERTY(bool canUndo READ canUndo NOTIFY historyChanged)
    Q_PROPERTY(bool canRedo READ canRedo NOTIFY historyChanged)
public:
    explicit AppSettings(QObject *parent = nullptr);
    QString theme() const;
    void setTheme(const QString &value);
    QColor accentColor() const;
    void setAccentColor(const QColor &value);
    double surfaceOpacity() const;
    void setSurfaceOpacity(double value);
    int cornerRadius() const;
    void setCornerRadius(int value);
    double interfaceScale() const;
    void setInterfaceScale(double value);
    QString uiDensity() const;
    void setUiDensity(const QString &value);
    QString cardStyle() const;
    void setCardStyle(const QString &value);
    QString navigationStyle() const;
    void setNavigationStyle(const QString &value);
    bool pixelModelMode() const;
    void setPixelModelMode(bool value);
    double modelScale() const;
    void setModelScale(double value);
    double modelRotationSpeed() const;
    void setModelRotationSpeed(double value);
    double modelLightIntensity() const;
    void setModelLightIntensity(double value);
    QString customModelUrl() const;
    QVariantMap modelViewerSettings() const;
    void setModelViewerSettings(const QVariantMap &settings);
    Q_INVOKABLE bool importModel();
    Q_INVOKABLE QString logFilePath() const;
    Q_INVOKABLE QString readLogTail(int maxLines = 250) const;
    Q_INVOKABLE bool openLogFolder() const;
    Q_INVOKABLE bool copyLogsToClipboard() const;
    QString currentScene() const;
    void setCurrentScene(const QString &value);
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
    QVariantList userPresets() const;
    QStringList favoriteScenes() const;
    Q_INVOKABLE void toggleFavoriteScene(const QString &scene);
    QStringList widgetOrder() const;
    Q_INVOKABLE void moveWidgetItem(const QString &widgetId, int direction);
    Q_INVOKABLE bool chooseAccentColor();
    QVariantMap backgroundEffects() const;
    double backgroundEffectsIntensity() const;
    void setBackgroundEffectsIntensity(double value);
    Q_INVOKABLE void setBackgroundEffectEnabled(const QString &name, bool enabled);
    Q_INVOKABLE bool savePreset(const QString &name, const QString &scene, const QString &theme, const QColor &color, double metalness, double roughness, bool rain, bool snow, bool fog, bool aurora);
    Q_INVOKABLE void removePreset(int index);
    Q_INVOKABLE bool exportPresets();
    Q_INVOKABLE bool importPresets();
    double sceneMetalness() const;
    void setSceneMetalness(double value);
    double sceneRoughness() const;
    void setSceneRoughness(double value);
    bool postGlowEnabled() const;
    void setPostGlowEnabled(bool value);
    bool postVignetteEnabled() const;
    void setPostVignetteEnabled(bool value);
    bool postColorAdjustmentsEnabled() const;
    void setPostColorAdjustmentsEnabled(bool value);
    bool postCrtEnabled() const;
    void setPostCrtEnabled(bool value);
    bool postGlitchEnabled() const;
    void setPostGlitchEnabled(bool value);
    double postGlitchIntensity() const;
    void setPostGlitchIntensity(double value);
    double postGlowIntensity() const;
    void setPostGlowIntensity(double value);
    double postVignetteStrength() const;
    void setPostVignetteStrength(double value);
    QString sceneTextureUrl() const;
    QString environmentMapUrl() const;
    Q_INVOKABLE bool importEnvironmentMap();
    Q_INVOKABLE void clearEnvironmentMap();
    bool canUndo() const;
    bool canRedo() const;
    Q_INVOKABLE void undo();
    Q_INVOKABLE void redo();
    Q_INVOKABLE bool importSceneTexture();
    Q_INVOKABLE void clearSceneTexture();
signals:
    void themeChanged();
    void appearanceChanged();
    void currentSceneChanged();
    void languageChanged();
    void performanceChanged();
    void weatherRainChanged();
    void weatherSnowChanged();
    void weatherFogChanged();
    void weatherAuroraChanged();
    void sceneColorChanged();
    void userPresetsChanged();
    void favoritesChanged();
    void widgetLayoutChanged();
    void sceneMetalnessChanged();
    void sceneRoughnessChanged();
    void postProcessingChanged();
    void backgroundEffectsChanged();
    void sceneTextureChanged();
    void environmentMapChanged();
    void historyChanged();
private:
    QVariantMap makeSnapshot() const;
    void scheduleHistoryCapture();
    void captureHistory();
    void applySnapshot(const QVariantMap &snapshot);
    QSettings m_settings;
    QTimer m_historyTimer;
    QList<QVariantMap> m_history;
    int m_historyIndex = -1;
    bool m_restoringHistory = false;
};
