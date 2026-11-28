#include "AppSettings.h"
AppSettings::AppSettings(QObject *parent) : QObject(parent), m_settings("CodeWall", "CodeWall3D") {}
QString AppSettings::theme() const { return m_settings.value("interface/theme", "liquid").toString(); }
void AppSettings::setTheme(const QString &v) { if (v == theme()) return; m_settings.setValue("interface/theme", v); emit themeChanged(); }
QString AppSettings::language() const { return m_settings.value("interface/language", "ru").toString(); }
void AppSettings::setLanguage(const QString &v) { if (v == language()) return; m_settings.setValue("interface/language", v); emit languageChanged(); }
QString AppSettings::performance() const { return m_settings.value("render/performance", "balanced").toString(); }
void AppSettings::setPerformance(const QString &v) { if (v == performance()) return; m_settings.setValue("render/performance", v); emit performanceChanged(); }
