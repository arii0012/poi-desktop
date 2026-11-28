#include "AppSettings.h"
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
