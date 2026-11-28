#include "AppSettings.h"
#include <QDir>
#include <QFile>
#include <QSaveFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QStandardPaths>
#include <QFileDialog>
#include <QFileInfo>
#include <QUrl>
AppSettings::AppSettings(QObject *parent) : QObject(parent), m_settings("CodeWall", "CodeWall3D") {}
QString AppSettings::theme() const { return m_settings.value("interface/theme", "liquid").toString(); }
void AppSettings::setTheme(const QString &v) { if (v == theme()) return; m_settings.setValue("interface/theme", v); emit themeChanged(); }
QString AppSettings::language() const { return m_settings.value("interface/language", "ru").toString(); }
void AppSettings::setLanguage(const QString &v) { if (v == language()) return; m_settings.setValue("interface/language", v); emit languageChanged(); }
QString AppSettings::performance() const { return m_settings.value("render/performance", "balanced").toString(); }
void AppSettings::setPerformance(const QString &v) { if (v == performance()) return; m_settings.setValue("render/performance", v); emit performanceChanged(); }

bool AppSettings::weatherRain() const { return m_settings.value("weather/rain", false).toBool(); }
void AppSettings::setWeatherRain(bool v) { if (v == weatherRain()) return; m_settings.setValue("weather/rain", v); emit weatherRainChanged(); }
bool AppSettings::weatherSnow() const { return m_settings.value("weather/snow", false).toBool(); }
void AppSettings::setWeatherSnow(bool v) { if (v == weatherSnow()) return; m_settings.setValue("weather/snow", v); emit weatherSnowChanged(); }
bool AppSettings::weatherFog() const { return m_settings.value("weather/fog", false).toBool(); }
void AppSettings::setWeatherFog(bool v) { if (v == weatherFog()) return; m_settings.setValue("weather/fog", v); emit weatherFogChanged(); }
bool AppSettings::weatherAurora() const { return m_settings.value("weather/aurora", false).toBool(); }
void AppSettings::setWeatherAurora(bool v) { if (v == weatherAurora()) return; m_settings.setValue("weather/aurora", v); emit weatherAuroraChanged(); }

QColor AppSettings::sceneColor() const { return m_settings.value("scene/color", QColor("#477be9")).value<QColor>(); }
void AppSettings::setSceneColor(const QColor &v) { if (v == sceneColor()) return; m_settings.setValue("scene/color", v); emit sceneColorChanged(); }


namespace {
QString presetStorePath() {
    const QString directory = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(directory);
    return directory + "/presets.json";
}
QJsonArray readPresetArray() {
    QFile file(presetStorePath());
    if (!file.open(QIODevice::ReadOnly)) return {};
    const QJsonDocument document = QJsonDocument::fromJson(file.readAll());
    return document.isArray() ? document.array() : QJsonArray{};
}
bool writePresetArray(const QJsonArray &presets) {
    QSaveFile file(presetStorePath());
    if (!file.open(QIODevice::WriteOnly)) return false;
    const QByteArray data = QJsonDocument(presets).toJson(QJsonDocument::Indented);
    if (file.write(data) != data.size()) {
        file.cancelWriting();
        return false;
    }
    return file.commit();
}
}

QVariantList AppSettings::userPresets() const {
    QVariantList result;
    const QJsonArray presets = readPresetArray();
    for (const QJsonValue &value : presets) {
        if (value.isObject()) result.append(value.toObject().toVariantMap());
    }
    return result;
}

bool AppSettings::savePreset(const QString &name, const QString &scene, const QString &theme, const QColor &color, double metalness, double roughness, bool rain, bool snow, bool fog, bool aurora) {
    const QString cleanName = name.trimmed();
    if (cleanName.isEmpty() || cleanName.size() > 48 || scene.isEmpty() || !color.isValid()) return false;
    QJsonArray presets = readPresetArray();
    if (presets.size() >= 100) return false;
    QJsonObject preset;
    preset.insert("name", cleanName);
    preset.insert("scene", scene);
    preset.insert("theme", theme);
    preset.insert("color", color.name(QColor::HexArgb));
    preset.insert("metalness", qBound(0.0, metalness, 1.0));
    preset.insert("roughness", qBound(0.02, roughness, 1.0));
    preset.insert("rain", rain);
    preset.insert("snow", snow);
    preset.insert("fog", fog);
    preset.insert("aurora", aurora);
    presets.append(preset);
    if (!writePresetArray(presets)) return false;
    emit userPresetsChanged();
    return true;
}

void AppSettings::removePreset(int index) {
    QJsonArray presets = readPresetArray();
    if (index < 0 || index >= presets.size()) return;
    presets.removeAt(index);
    if (writePresetArray(presets)) emit userPresetsChanged();
}

double AppSettings::sceneMetalness() const { return m_settings.value("scene/metalness", 0.72).toDouble(); }
void AppSettings::setSceneMetalness(double v) { v = qBound(0.0, v, 1.0); if (qFuzzyCompare(v + 1.0, sceneMetalness() + 1.0)) return; m_settings.setValue("scene/metalness", v); emit sceneMetalnessChanged(); }
double AppSettings::sceneRoughness() const { return m_settings.value("scene/roughness", 0.19).toDouble(); }
void AppSettings::setSceneRoughness(double v) { v = qBound(0.02, v, 1.0); if (qFuzzyCompare(v + 1.0, sceneRoughness() + 1.0)) return; m_settings.setValue("scene/roughness", v); emit sceneRoughnessChanged(); }

QString AppSettings::sceneTextureUrl() const {
    return m_settings.value("scene/textureUrl").toString();
}

bool AppSettings::importSceneTexture() {
    const QString fileName = QFileDialog::getOpenFileName(
        nullptr,
        tr("Import scene texture"),
        QString(),
        tr("Image textures (*.png *.jpg *.jpeg *.bmp *.webp)")
    );
    if (fileName.isEmpty())
        return false;

    const QFileInfo info(fileName);
    if (!info.exists() || !info.isFile())
        return false;

    const QString url = QUrl::fromLocalFile(info.absoluteFilePath()).toString();
    if (url == sceneTextureUrl())
        return true;

    m_settings.setValue("scene/textureUrl", url);
    emit sceneTextureChanged();
    return true;
}

void AppSettings::clearSceneTexture() {
    if (sceneTextureUrl().isEmpty())
        return;
    m_settings.remove("scene/textureUrl");
    emit sceneTextureChanged();
}

QString AppSettings::environmentMapUrl() const {
    return m_settings.value("scene/environmentMapUrl").toString();
}

bool AppSettings::importEnvironmentMap() {
    const QString fileName = QFileDialog::getOpenFileName(
        nullptr,
        tr("Import environment map"),
        QString(),
        tr("Environment maps (*.hdr *.exr *.png *.jpg *.jpeg *.webp)")
    );
    if (fileName.isEmpty())
        return false;

    const QFileInfo info(fileName);
    if (!info.exists() || !info.isFile())
        return false;

    const QString url = QUrl::fromLocalFile(info.absoluteFilePath()).toString();
    if (url == environmentMapUrl())
        return true;

    m_settings.setValue("scene/environmentMapUrl", url);
    emit environmentMapChanged();
    return true;
}

void AppSettings::clearEnvironmentMap() {
    if (environmentMapUrl().isEmpty())
        return;
    m_settings.remove("scene/environmentMapUrl");
    emit environmentMapChanged();
}
