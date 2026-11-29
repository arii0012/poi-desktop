#include "AppSettings.h"
#include <QDir>
#include <QFile>
#include <QSaveFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QStandardPaths>
#include <QSettings>
#include <QFileDialog>
#include <QDialog>
#include <QColorDialog>
#include <QFileInfo>
#include <QImageReader>
#include <QJsonValue>
#include <QUrl>
#include <QDesktopServices>
#include <QGuiApplication>
#include <QClipboard>
#include <QStringList>
namespace {
QString poidesterOpenFile(const QString &title, const QString &filter) {
    QFileDialog dialog(nullptr, title);
    dialog.setOption(QFileDialog::DontUseNativeDialog, true);
    dialog.setAcceptMode(QFileDialog::AcceptOpen);
    dialog.setFileMode(QFileDialog::ExistingFile);
    dialog.setNameFilter(filter);
    if (dialog.exec() != QDialog::Accepted)
        return {};
    return dialog.selectedFiles().value(0);
}

QString poidesterSaveFile(const QString &title, const QString &suggestedName, const QString &filter) {
    QFileDialog dialog(nullptr, title);
    dialog.setOption(QFileDialog::DontUseNativeDialog, true);
    dialog.setAcceptMode(QFileDialog::AcceptSave);
    dialog.setFileMode(QFileDialog::AnyFile);
    dialog.setNameFilter(filter);
    dialog.selectFile(suggestedName);
    if (dialog.exec() != QDialog::Accepted)
        return {};
    return dialog.selectedFiles().value(0);
}
}

AppSettings::AppSettings(QObject *parent) : QObject(parent), m_settings("Poidester", "poidester") {
    // Preserve user preferences from the previous product identity on first launch.
    QSettings legacySettings("CodeWall", "CodeWall3D");
    if (m_settings.allKeys().isEmpty() && !legacySettings.allKeys().isEmpty()) {
        for (const QString &key : legacySettings.allKeys())
            m_settings.setValue(key, legacySettings.value(key));
        m_settings.sync();
    }
    if (!m_settings.value("modelViewer/centeredPreviewV2", false).toBool()) {
        m_settings.setValue("modelViewer/offsetY", 0.0);
        m_settings.setValue("modelViewer/floating", false);
        m_settings.setValue("modelViewer/centeredPreviewV2", true);
        m_settings.sync();
    }
    m_historyTimer.setSingleShot(true);
    m_historyTimer.setInterval(250);
    connect(&m_historyTimer, &QTimer::timeout, this, &AppSettings::captureHistory);
    const auto watch = [this](auto signal) {
        connect(this, signal, this, [this]() { scheduleHistoryCapture(); });
    };
    watch(&AppSettings::themeChanged);
    watch(&AppSettings::currentSceneChanged);
    watch(&AppSettings::performanceChanged);
    watch(&AppSettings::weatherRainChanged);
    watch(&AppSettings::weatherSnowChanged);
    watch(&AppSettings::weatherFogChanged);
    watch(&AppSettings::weatherAuroraChanged);
    watch(&AppSettings::sceneColorChanged);
    watch(&AppSettings::sceneMetalnessChanged);
    watch(&AppSettings::sceneRoughnessChanged);
    captureHistory();
}
QString AppSettings::theme() const { return m_settings.value("interface/theme", "liquid").toString(); }
void AppSettings::setTheme(const QString &v) { if (v == theme()) return; m_settings.setValue("interface/theme", v); emit themeChanged(); }
QColor AppSettings::accentColor() const {
    const QColor stored = m_settings.value("appearance/accent", QColor("#6e9fff")).value<QColor>();
    return stored.isValid() ? stored : QColor("#6e9fff");
}
void AppSettings::setAccentColor(const QColor &value) {
    if (!value.isValid() || value == accentColor()) return;
    m_settings.setValue("appearance/accent", value);
    emit appearanceChanged();
}
QVariantMap AppSettings::backgroundEffects() const {
    QVariantMap result;
    const QStringList names{"boids", "beam", "grid", "gradient", "stars", "zigzag", "cursorGlow", "plasma", "flux", "liquid", "dotfield", "rings"};
    for (const QString &name : names)
        result.insert(name, m_settings.value(QStringLiteral("backgroundEffects/") + name,
                                             name == QStringLiteral("gradient") || name == QStringLiteral("grid")).toBool());
    return result;
}
double AppSettings::backgroundEffectsIntensity() const {
    return qBound(0.35, m_settings.value(QStringLiteral("backgroundEffects/intensity"), 1.0).toDouble(), 1.0);
}
void AppSettings::setBackgroundEffectsIntensity(double value) {
    value = qBound(0.35, value, 1.0);
    if (qFuzzyCompare(value + 1.0, backgroundEffectsIntensity() + 1.0)) return;
    m_settings.setValue(QStringLiteral("backgroundEffects/intensity"), value);
    emit backgroundEffectsChanged();
}
void AppSettings::setBackgroundEffectEnabled(const QString &name, bool enabled) {
    static const QStringList allowed{"boids", "beam", "grid", "gradient", "stars", "zigzag", "cursorGlow", "plasma", "flux", "liquid", "dotfield", "rings"};
    if (!allowed.contains(name)) return;
    const QString key = QStringLiteral("backgroundEffects/") + name;
    if (m_settings.value(key, name == QStringLiteral("gradient") || name == QStringLiteral("grid")).toBool() == enabled) return;
    m_settings.setValue(key, enabled);
    emit backgroundEffectsChanged();
}
bool AppSettings::chooseAccentColor() {
    QColorDialog dialog(accentColor(), nullptr);
    dialog.setOption(QColorDialog::DontUseNativeDialog, true);
    dialog.setOption(QColorDialog::ShowAlphaChannel, false);
    dialog.setWindowTitle(tr("Choose interface accent"));
    if (dialog.exec() != QDialog::Accepted) return false;
    const QColor chosen = dialog.selectedColor();
    if (!chosen.isValid()) return false;
    setAccentColor(chosen);
    return true;
}
double AppSettings::surfaceOpacity() const {
    return qBound(0.55, m_settings.value("appearance/surfaceOpacity", 0.94).toDouble(), 1.0);
}
void AppSettings::setSurfaceOpacity(double value) {
    value = qBound(0.55, value, 1.0);
    if (qFuzzyCompare(value + 1.0, surfaceOpacity() + 1.0)) return;
    m_settings.setValue("appearance/surfaceOpacity", value);
    emit appearanceChanged();
}
int AppSettings::cornerRadius() const {
    return qBound(8, m_settings.value("appearance/cornerRadius", 18).toInt(), 30);
}
void AppSettings::setCornerRadius(int value) {
    value = qBound(8, value, 30);
    if (value == cornerRadius()) return;
    m_settings.setValue("appearance/cornerRadius", value);
    emit appearanceChanged();
}
double AppSettings::interfaceScale() const {
    return qBound(0.85, m_settings.value("appearance/interfaceScale", 1.0).toDouble(), 1.15);
}
void AppSettings::setInterfaceScale(double value) {
    value = qBound(0.85, value, 1.15);
    if (qFuzzyCompare(value + 1.0, interfaceScale() + 1.0)) return;
    m_settings.setValue("appearance/interfaceScale", value);
    emit appearanceChanged();
}
QString AppSettings::uiDensity() const {
    const QString value = m_settings.value("appearance/uiDensity", "comfortable").toString();
    return (value == "compact" || value == "spacious") ? value : QStringLiteral("comfortable");
}
void AppSettings::setUiDensity(const QString &value) {
    if (value != "compact" && value != "comfortable" && value != "spacious") return;
    if (value == uiDensity()) return;
    m_settings.setValue("appearance/uiDensity", value);
    emit appearanceChanged();
}
QString AppSettings::cardStyle() const {
    const QString value = m_settings.value(QStringLiteral("appearance/cardStyle"), QStringLiteral("glass")).toString();
    return value == "solid" || value == "outline" ? value : QStringLiteral("glass");
}
void AppSettings::setCardStyle(const QString &value) {
    if (value != "glass" && value != "solid" && value != "outline") return;
    if (value == cardStyle()) return;
    m_settings.setValue(QStringLiteral("appearance/cardStyle"), value);
    emit appearanceChanged();
}
QString AppSettings::navigationStyle() const { return m_settings.value("appearance/navigationStyle", "glass").toString(); }
void AppSettings::setNavigationStyle(const QString &value) {
    static const QStringList allowed{"glass", "dock", "pill", "gooey"};
    if (!allowed.contains(value) || value == navigationStyle()) return;
    m_settings.setValue("appearance/navigationStyle", value);
    emit appearanceChanged();
}
bool AppSettings::pixelModelMode() const { return m_settings.value("models/pixelMode", false).toBool(); }
void AppSettings::setPixelModelMode(bool value) {
    if (value == pixelModelMode()) return;
    m_settings.setValue("models/pixelMode", value);
    emit appearanceChanged();
}
double AppSettings::modelScale() const { return qBound(0.55, m_settings.value("models/scale", 1.0).toDouble(), 1.65); }
void AppSettings::setModelScale(double value) {
    value = qBound(0.55, value, 1.65);
    if (qFuzzyCompare(value + 1.0, modelScale() + 1.0)) return;
    m_settings.setValue("models/scale", value);
    emit appearanceChanged();
}
double AppSettings::modelRotationSpeed() const { return qBound(0.25, m_settings.value("models/rotationSpeed", 1.0).toDouble(), 2.5); }
void AppSettings::setModelRotationSpeed(double value) {
    value = qBound(0.25, value, 2.5);
    if (qFuzzyCompare(value + 1.0, modelRotationSpeed() + 1.0)) return;
    m_settings.setValue("models/rotationSpeed", value);
    emit appearanceChanged();
}
double AppSettings::modelLightIntensity() const { return qBound(0.25, m_settings.value("models/lightIntensity", 1.0).toDouble(), 2.5); }
void AppSettings::setModelLightIntensity(double value) {
    value = qBound(0.25, value, 2.5);
    if (qFuzzyCompare(value + 1.0, modelLightIntensity() + 1.0)) return;
    m_settings.setValue("models/lightIntensity", value);
    emit appearanceChanged();
}

QVariantMap AppSettings::modelViewerSettings() const {
    return {
        {"startAngle", m_settings.value("modelViewer/startAngle", -30.0).toDouble()},
        {"rotationX", m_settings.value("modelViewer/rotationX", 0.0).toDouble()},
        {"rotationY", m_settings.value("modelViewer/rotationY", 0.0).toDouble()},
        {"rotationZ", m_settings.value("modelViewer/rotationZ", 0.0).toDouble()},
        {"tilt", m_settings.value("modelViewer/tilt", 14.0).toDouble()},
        {"environmentIntensity", m_settings.value("modelViewer/environmentIntensity", 1.8).toDouble()},
        {"autoRotateDelay", m_settings.value("modelViewer/autoRotateDelay", 4.1).toDouble()},
        {"shadowOpacity", m_settings.value("modelViewer/shadowOpacity", 0.7).toDouble()},
        {"offsetX", m_settings.value("modelViewer/offsetX", 0.0).toDouble()},
        {"offsetY", m_settings.value("modelViewer/offsetY", 0.0).toDouble()},
        {"offsetZ", m_settings.value("modelViewer/offsetZ", 0.0).toDouble()},
        {"exposure", m_settings.value("modelViewer/exposure", 2.0).toDouble()},
        {"autoRotateSpeed", m_settings.value("modelViewer/autoRotateSpeed", 0.3).toDouble()},
        {"autoRotate", m_settings.value("modelViewer/autoRotate", true).toBool()},
        {"floating", m_settings.value("modelViewer/floating", true).toBool()}
    };
}
void AppSettings::setModelViewerSettings(const QVariantMap &values) {
    const QVariantMap current = modelViewerSettings();
    const auto number = [&values](const QString &key, double fallback, double minimum, double maximum) {
        bool ok = false;
        const double parsed = values.value(key, fallback).toDouble(&ok);
        return qBound(minimum, ok ? parsed : fallback, maximum);
    };
    const QVariantMap next {
        {"startAngle", number("startAngle", -30.0, -180.0, 180.0)},
        {"rotationX", number("rotationX", 0.0, -180.0, 180.0)},
        {"rotationY", number("rotationY", 0.0, -180.0, 180.0)},
        {"rotationZ", number("rotationZ", 0.0, -180.0, 180.0)},
        {"tilt", number("tilt", 14.0, -25.0, 75.0)},
        {"environmentIntensity", number("environmentIntensity", 1.8, 0.0, 4.0)},
        {"autoRotateDelay", number("autoRotateDelay", 4.1, 0.0, 30.0)},
        {"shadowOpacity", number("shadowOpacity", 0.7, 0.0, 1.0)},
        {"offsetX", number("offsetX", 0.0, -2.0, 2.0)},
        {"offsetY", number("offsetY", 0.0, -2.0, 2.0)},
        {"offsetZ", number("offsetZ", 0.0, -2.0, 2.0)},
        {"exposure", number("exposure", 2.0, 0.25, 4.0)},
        {"autoRotateSpeed", number("autoRotateSpeed", 0.3, 0.05, 2.0)},
        {"autoRotate", values.value("autoRotate", current.value("autoRotate", true)).toBool()},
        {"floating", values.value("floating", current.value("floating", true)).toBool()}
    };
    if (next == current) return;
    for (auto it = next.cbegin(); it != next.cend(); ++it)
        m_settings.setValue(QStringLiteral("modelViewer/") + it.key(), it.value());
    emit appearanceChanged();
}

QString AppSettings::customModelUrl() const { return m_settings.value("models/customModelUrl").toString(); }
bool AppSettings::importModel() {
    const QString fileName = poidesterOpenFile(tr("Import 3D model"), tr("3D models (*.glb *.gltf)"));
    if (fileName.isEmpty()) return false;
    const QFileInfo info(fileName);
    const QString suffix = info.suffix().toLower();
    if ((suffix != QStringLiteral("glb") && suffix != QStringLiteral("gltf")) ||
        !info.isFile() || info.size() < 20 || info.size() > 512LL * 1024 * 1024)
        return false;

    QFile modelFile(info.absoluteFilePath());
    if (!modelFile.open(QIODevice::ReadOnly))
        return false;
    if (suffix == QStringLiteral("glb")) {
        const QByteArray header = modelFile.read(12);
        if (header.size() != 12 || header.left(4) != QByteArrayLiteral("glTF"))
            return false;
        const auto readU32 = [&header](int offset) {
            const auto *p = reinterpret_cast<const uchar *>(header.constData() + offset);
            return quint32(p[0]) | (quint32(p[1]) << 8) | (quint32(p[2]) << 16) | (quint32(p[3]) << 24);
        };
        if (readU32(4) != 2 || readU32(8) != quint32(info.size()))
            return false;
    } else {
        if (info.size() > 64LL * 1024 * 1024)
            return false;
        QJsonParseError parseError;
        const QJsonDocument document = QJsonDocument::fromJson(modelFile.readAll(), &parseError);
        if (parseError.error != QJsonParseError::NoError || !document.isObject() ||
            document.object().value(QStringLiteral("asset")).toObject().value(QStringLiteral("version")).toString() != QStringLiteral("2.0"))
            return false;
    }
    const QString canonicalPath = info.canonicalFilePath();
    if (canonicalPath.isEmpty())
        return false;
    const QString url = QUrl::fromLocalFile(canonicalPath).toString();
    if (url == customModelUrl()) return true;
    m_settings.setValue("models/customModelUrl", url);
    emit appearanceChanged();
    return true;
}



QString AppSettings::logFilePath() const {
    return QStandardPaths::writableLocation(QStandardPaths::AppLocalDataLocation)
        + QStringLiteral("/logs/Poidester.log");
}

QString AppSettings::readLogTail(int maxLines) const {
    QFile file(logFilePath());
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
        return tr("Журнал пока недоступен.", "The log file is not available yet.");
    const QStringList lines = QString::fromUtf8(file.readAll()).split(QLatin1Char('\n'));
    const int count = qBound(1, maxLines, 1000);
    const int start = qMax(0, lines.size() - count);
    return lines.mid(start).join(QLatin1Char('\n')).trimmed();
}

bool AppSettings::openLogFolder() const {
    const QFileInfo info(logFilePath());
    QDir().mkpath(info.absolutePath());
    return QDesktopServices::openUrl(QUrl::fromLocalFile(info.absolutePath()));
}

bool AppSettings::copyLogsToClipboard() const {
    const QString text = readLogTail(1000);
    if (text.isEmpty())
        return false;
    if (auto *clipboard = QGuiApplication::clipboard()) {
        clipboard->setText(text);
        return true;
    }
    return false;
}

QString AppSettings::currentScene() const {
    static const QStringList allowed{"PBR Sphere", "Cube", "Torus", "Cylinder", "Cone", "Sofa", "Armchair", "Coffee Table", "Desk Lamp", "Indoor Plant", "Bookshelf", "Floor Speaker", "Bar Stool", "Vase", "Imported Model", "Planet", "Ocean", "Black Hole", "Particles", "Neuro Tunnel", "Asteroids", "Gaming PC", "Retro Console", "Laptop", "Tablet", "Smartphone", "Mechanical Keyboard", "Studio Monitor", "Headphones", "Camera", "Drone", "Refrigerator", "Microwave", "Coffee Machine", "Desk Fan", "Robot Vacuum", "Washing Machine", "Smart Speaker", "Projector", "Game Controller", "VR Headset", "Modern Desk", "Office Chair", "Bookshelf XL", "Bed", "Wardrobe", "Dining Table", "Dining Chair", "Floor Lamp", "Wall Clock", "Sofa XL", "Plant Pot", "Table Vase", "Desk Organizer", "Pendant Light", "Fish Tank", "Skateboard", "Bicycle", "Sports Car", "Rocket", "Satellite", "Robot Character", "Astronaut", "Alien", "Knight", "Cute Monster", "Voxel Hero", "Training Dummy", "Crystal", "Mini Planet", "Portal"};
    const QString stored = m_settings.value("scene/current", "PBR Sphere").toString();
    return allowed.contains(stored) ? stored : QStringLiteral("PBR Sphere");
}
void AppSettings::setCurrentScene(const QString &v) {
    static const QStringList allowed{"PBR Sphere", "Cube", "Torus", "Cylinder", "Cone", "Sofa", "Armchair", "Coffee Table", "Desk Lamp", "Indoor Plant", "Bookshelf", "Floor Speaker", "Bar Stool", "Vase", "Imported Model", "Planet", "Ocean", "Black Hole", "Particles", "Neuro Tunnel", "Asteroids", "Gaming PC", "Retro Console", "Laptop", "Tablet", "Smartphone", "Mechanical Keyboard", "Studio Monitor", "Headphones", "Camera", "Drone", "Refrigerator", "Microwave", "Coffee Machine", "Desk Fan", "Robot Vacuum", "Washing Machine", "Smart Speaker", "Projector", "Game Controller", "VR Headset", "Modern Desk", "Office Chair", "Bookshelf XL", "Bed", "Wardrobe", "Dining Table", "Dining Chair", "Floor Lamp", "Wall Clock", "Sofa XL", "Plant Pot", "Table Vase", "Desk Organizer", "Pendant Light", "Fish Tank", "Skateboard", "Bicycle", "Sports Car", "Rocket", "Satellite", "Robot Character", "Astronaut", "Alien", "Knight", "Cute Monster", "Voxel Hero", "Training Dummy", "Crystal", "Mini Planet", "Portal"};
    const QString scene = allowed.contains(v) ? v : QStringLiteral("PBR Sphere");
    if (scene == currentScene()) return;
    m_settings.setValue("scene/current", scene);
    emit currentSceneChanged();
}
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

QStringList AppSettings::favoriteScenes() const {
    return m_settings.value(QStringLiteral("wallpapers/favorites")).toStringList();
}
void AppSettings::toggleFavoriteScene(const QString &scene) {
    static const QStringList allowed{
        QStringLiteral("PBR Sphere"), QStringLiteral("Cube"), QStringLiteral("Torus"), QStringLiteral("Cylinder"), QStringLiteral("Cone"), QStringLiteral("Sofa"), QStringLiteral("Armchair"), QStringLiteral("Coffee Table"), QStringLiteral("Desk Lamp"), QStringLiteral("Indoor Plant"), QStringLiteral("Bookshelf"), QStringLiteral("Floor Speaker"), QStringLiteral("Bar Stool"), QStringLiteral("Vase"), QStringLiteral("Planet"), QStringLiteral("Ocean"),
        QStringLiteral("Black Hole"), QStringLiteral("Particles"),
        QStringLiteral("Neuro Tunnel"), QStringLiteral("Asteroids")
    };
    if (!allowed.contains(scene)) return;
    QStringList favorites = favoriteScenes();
    if (favorites.contains(scene)) favorites.removeAll(scene);
    else favorites.append(scene);
    m_settings.setValue(QStringLiteral("wallpapers/favorites"), favorites);
    emit favoritesChanged();
}
QStringList AppSettings::widgetOrder() const {
    const QStringList defaults{
        QStringLiteral("clock"), QStringLiteral("calendar"), QStringLiteral("quote"),
        QStringLiteral("system"), QStringLiteral("music"), QStringLiteral("pomodoro"),
        QStringLiteral("atmosphere")
    };
    const QStringList stored = m_settings.value(QStringLiteral("widgets/order")).toStringList();
    QStringList result;
    for (const QString &id : stored)
        if (defaults.contains(id) && !result.contains(id)) result.append(id);
    for (const QString &id : defaults)
        if (!result.contains(id)) result.append(id);
    return result;
}
void AppSettings::moveWidgetItem(const QString &widgetId, int direction) {
    if (direction != -1 && direction != 1) return;
    QStringList order = widgetOrder();
    const int from = order.indexOf(widgetId);
    const int to = from + direction;
    if (from < 0 || to < 0 || to >= order.size()) return;
    order.move(from, to);
    m_settings.setValue(QStringLiteral("widgets/order"), order);
    emit widgetLayoutChanged();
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
    static const QStringList allowedScenes{"PBR Sphere", "Cube", "Torus", "Cylinder", "Cone", "Sofa", "Armchair", "Coffee Table", "Desk Lamp", "Indoor Plant", "Bookshelf", "Floor Speaker", "Bar Stool", "Vase", "Imported Model", "Planet", "Ocean", "Black Hole", "Particles", "Neuro Tunnel", "Asteroids", "Gaming PC", "Retro Console", "Laptop", "Tablet", "Smartphone", "Mechanical Keyboard", "Studio Monitor", "Headphones", "Camera", "Drone", "Refrigerator", "Microwave", "Coffee Machine", "Desk Fan", "Robot Vacuum", "Washing Machine", "Smart Speaker", "Projector", "Game Controller", "VR Headset", "Modern Desk", "Office Chair", "Bookshelf XL", "Bed", "Wardrobe", "Dining Table", "Dining Chair", "Floor Lamp", "Wall Clock", "Sofa XL", "Plant Pot", "Table Vase", "Desk Organizer", "Pendant Light", "Fish Tank", "Skateboard", "Bicycle", "Sports Car", "Rocket", "Satellite", "Robot Character", "Astronaut", "Alien", "Knight", "Cute Monster", "Voxel Hero", "Training Dummy", "Crystal", "Mini Planet", "Portal"};
    static const QStringList allowedThemes{"liquid", "liquid-glass", "black-aura", "midnight", "aurora", "neon", "minimal", "sunset", "arctic", "graphite", "rose", "oceanic"};
    if (cleanName.isEmpty() || cleanName.size() > 48 || !allowedScenes.contains(scene) ||
        !allowedThemes.contains(theme) || !color.isValid()) return false;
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


bool AppSettings::exportPresets() {
    const QString fileName = poidesterSaveFile(tr("Export presets"), QStringLiteral("poidester-presets.json"),
        tr("poidester preset files (*.json)"));
    if (fileName.isEmpty()) return false;
    QJsonObject root;
    root.insert("format", QStringLiteral("Poidester-Presets"));
    root.insert("version", 1);
    root.insert("presets", readPresetArray());
    QSaveFile file(fileName);
    if (!file.open(QIODevice::WriteOnly)) return false;
    const QByteArray data = QJsonDocument(root).toJson(QJsonDocument::Indented);
    if (file.write(data) != data.size()) { file.cancelWriting(); return false; }
    return file.commit();
}

bool AppSettings::importPresets() {
    const QString fileName = poidesterOpenFile(tr("Import presets"), tr("poidester preset files (*.json)"));
    if (fileName.isEmpty()) return false;
    QFile file(fileName);
    if (!file.open(QIODevice::ReadOnly) || file.size() > 2 * 1024 * 1024) return false;
    QJsonParseError parseError;
    const QJsonDocument document = QJsonDocument::fromJson(file.readAll(), &parseError);
    if (parseError.error != QJsonParseError::NoError || !document.isObject()) return false;
    const QJsonObject root = document.object();
    const QString presetFormat = root.value("format").toString();
    if ((presetFormat != QStringLiteral("Poidester-Presets") && presetFormat != QStringLiteral("CodeWall3D-Presets")) ||
        root.value("version").toInt(-1) != 1 || !root.value("presets").isArray()) return false;
    const QJsonArray imported = root.value("presets").toArray();
    if (imported.size() > 100) return false;
    QJsonArray validated;
    for (const QJsonValue &entry : imported) {
        if (!entry.isObject()) return false;
        const QJsonObject p = entry.toObject();
        const QString name = p.value("name").toString().trimmed();
        const QString scene = p.value("scene").toString();
        const QString theme = p.value("theme").toString();
        const QColor color(p.value("color").toString());
        const QJsonValue metal = p.value("metalness");
        const QJsonValue rough = p.value("roughness");
        static const QStringList allowedScenes{"PBR Sphere", "Cube", "Torus", "Cylinder", "Cone", "Sofa", "Armchair", "Coffee Table", "Desk Lamp", "Indoor Plant", "Bookshelf", "Floor Speaker", "Bar Stool", "Vase", "Imported Model", "Planet", "Ocean", "Black Hole", "Particles", "Neuro Tunnel", "Asteroids", "Gaming PC", "Retro Console", "Laptop", "Tablet", "Smartphone", "Mechanical Keyboard", "Studio Monitor", "Headphones", "Camera", "Drone", "Refrigerator", "Microwave", "Coffee Machine", "Desk Fan", "Robot Vacuum", "Washing Machine", "Smart Speaker", "Projector", "Game Controller", "VR Headset", "Modern Desk", "Office Chair", "Bookshelf XL", "Bed", "Wardrobe", "Dining Table", "Dining Chair", "Floor Lamp", "Wall Clock", "Sofa XL", "Plant Pot", "Table Vase", "Desk Organizer", "Pendant Light", "Fish Tank", "Skateboard", "Bicycle", "Sports Car", "Rocket", "Satellite", "Robot Character", "Astronaut", "Alien", "Knight", "Cute Monster", "Voxel Hero", "Training Dummy", "Crystal", "Mini Planet", "Portal"};
        static const QStringList allowedThemes{"liquid", "liquid-glass", "black-aura", "midnight", "aurora", "neon", "minimal", "sunset", "arctic", "graphite", "rose", "oceanic"};
        if (name.isEmpty() || name.size() > 48 || !allowedScenes.contains(scene) ||
            !allowedThemes.contains(theme) || !color.isValid() ||
            !metal.isDouble() || !rough.isDouble() ||
            !p.value("rain").isBool() || !p.value("snow").isBool() ||
            !p.value("fog").isBool() || !p.value("aurora").isBool()) return false;
        const double metalness = metal.toDouble();
        const double roughness = rough.toDouble();
        if (!qIsFinite(metalness) || !qIsFinite(roughness) ||
            metalness < 0.0 || metalness > 1.0 || roughness < 0.02 || roughness > 1.0) return false;
        validated.append(p);
    }
    if (!writePresetArray(validated)) return false;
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

bool AppSettings::postGlowEnabled() const { return m_settings.value("postfx/glowEnabled", true).toBool(); }
void AppSettings::setPostGlowEnabled(bool value) {
    if (value == postGlowEnabled()) return;
    m_settings.setValue("postfx/glowEnabled", value);
    emit postProcessingChanged();
}
bool AppSettings::postVignetteEnabled() const { return m_settings.value("postfx/vignetteEnabled", false).toBool(); }
void AppSettings::setPostVignetteEnabled(bool value) {
    if (value == postVignetteEnabled()) return;
    m_settings.setValue("postfx/vignetteEnabled", value);
    emit postProcessingChanged();
}
bool AppSettings::postColorAdjustmentsEnabled() const { return m_settings.value("postfx/colorAdjustmentsEnabled", false).toBool(); }
void AppSettings::setPostColorAdjustmentsEnabled(bool value) {
    if (value == postColorAdjustmentsEnabled()) return;
    m_settings.setValue("postfx/colorAdjustmentsEnabled", value);
    emit postProcessingChanged();
}

bool AppSettings::postCrtEnabled() const { return m_settings.value("postfx/crtEnabled", false).toBool(); }
void AppSettings::setPostCrtEnabled(bool value) {
    if (value == postCrtEnabled()) return;
    m_settings.setValue("postfx/crtEnabled", value);
    emit postProcessingChanged();
}
bool AppSettings::postGlitchEnabled() const { return m_settings.value("postfx/glitchEnabled", false).toBool(); }
void AppSettings::setPostGlitchEnabled(bool value) {
    if (value == postGlitchEnabled()) return;
    m_settings.setValue("postfx/glitchEnabled", value);
    emit postProcessingChanged();
}
double AppSettings::postGlitchIntensity() const { return m_settings.value("postfx/glitchIntensity", 0.35).toDouble(); }
void AppSettings::setPostGlitchIntensity(double value) {
    value = qBound(0.0, value, 1.0);
    if (qFuzzyCompare(value + 1.0, postGlitchIntensity() + 1.0)) return;
    m_settings.setValue("postfx/glitchIntensity", value);
    emit postProcessingChanged();
}

double AppSettings::postGlowIntensity() const { return m_settings.value("postfx/glowIntensity", 1.35).toDouble(); }
void AppSettings::setPostGlowIntensity(double value) {
    value = qBound(0.0, value, 4.0);
    if (qFuzzyCompare(value + 1.0, postGlowIntensity() + 1.0)) return;
    m_settings.setValue("postfx/glowIntensity", value);
    emit postProcessingChanged();
}
double AppSettings::postVignetteStrength() const { return m_settings.value("postfx/vignetteStrength", 0.35).toDouble(); }
void AppSettings::setPostVignetteStrength(double value) {
    value = qBound(0.0, value, 1.0);
    if (qFuzzyCompare(value + 1.0, postVignetteStrength() + 1.0)) return;
    m_settings.setValue("postfx/vignetteStrength", value);
    emit postProcessingChanged();
}


QString AppSettings::sceneTextureUrl() const {
    return m_settings.value("scene/textureUrl").toString();
}

bool AppSettings::importSceneTexture() {
    const QString fileName = poidesterOpenFile(tr("Import scene texture"),
        tr("Image textures (*.png *.jpg *.jpeg *.bmp *.webp)"));
    if (fileName.isEmpty())
        return false;

    const QFileInfo info(fileName);
    if (!info.exists() || !info.isFile() || info.size() <= 0 || info.size() > 128LL * 1024 * 1024)
        return false;

    // Decode once before storing the path: an arbitrary file with an image extension
    // must not become a broken texture in the 3D viewport.
    QImageReader reader(info.absoluteFilePath());
    reader.setAutoTransform(true);
    const QSize dimensions = reader.size();
    if (!dimensions.isValid() || dimensions.width() > 16384 || dimensions.height() > 16384 ||
        dimensions.width() * static_cast<qint64>(dimensions.height()) > 100000000LL ||
        !reader.canRead())
        return false;

    const QString url = QUrl::fromLocalFile(info.canonicalFilePath()).toString();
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
    const QString fileName = poidesterOpenFile(tr("Import environment map"),
        tr("Environment maps (*.hdr *.exr *.png *.jpg *.jpeg *.webp)"));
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

QVariantMap AppSettings::makeSnapshot() const {
    return {
        {"theme", theme()},
        {"scene", currentScene()},
        {"performance", performance()},
        {"color", sceneColor()},
        {"metalness", sceneMetalness()},
        {"roughness", sceneRoughness()},
        {"rain", weatherRain()},
        {"snow", weatherSnow()},
        {"fog", weatherFog()},
        {"aurora", weatherAurora()}
    };
}

void AppSettings::scheduleHistoryCapture() {
    if (!m_restoringHistory)
        m_historyTimer.start();
}

void AppSettings::captureHistory() {
    if (m_restoringHistory)
        return;
    const QVariantMap snapshot = makeSnapshot();
    if (m_historyIndex >= 0 && m_history.at(m_historyIndex) == snapshot)
        return;
    while (m_history.size() > m_historyIndex + 1)
        m_history.removeLast();
    m_history.append(snapshot);
    if (m_history.size() > 100)
        m_history.removeFirst();
    m_historyIndex = m_history.size() - 1;
    emit historyChanged();
}

bool AppSettings::canUndo() const { return m_historyIndex > 0; }
bool AppSettings::canRedo() const { return m_historyIndex >= 0 && m_historyIndex + 1 < m_history.size(); }

void AppSettings::applySnapshot(const QVariantMap &s) {
    m_historyTimer.stop();
    m_restoringHistory = true;
    setTheme(s.value("theme").toString());
    setCurrentScene(s.value("scene", "PBR Sphere").toString());
    setPerformance(s.value("performance").toString());
    setSceneColor(s.value("color").value<QColor>());
    setSceneMetalness(s.value("metalness").toDouble());
    setSceneRoughness(s.value("roughness").toDouble());
    setWeatherRain(s.value("rain").toBool());
    setWeatherSnow(s.value("snow").toBool());
    setWeatherFog(s.value("fog").toBool());
    setWeatherAurora(s.value("aurora").toBool());
    m_restoringHistory = false;
    emit historyChanged();
}

void AppSettings::undo() {
    if (!canUndo())
        return;
    --m_historyIndex;
    applySnapshot(m_history.at(m_historyIndex));
}

void AppSettings::redo() {
    if (!canRedo())
        return;
    ++m_historyIndex;
    applySnapshot(m_history.at(m_historyIndex));
}
