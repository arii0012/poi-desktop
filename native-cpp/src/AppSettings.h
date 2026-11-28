#pragma once
#include <QObject>
#include <QSettings>
class AppSettings final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString theme READ theme WRITE setTheme NOTIFY themeChanged)
    Q_PROPERTY(QString language READ language WRITE setLanguage NOTIFY languageChanged)
    Q_PROPERTY(QString performance READ performance WRITE setPerformance NOTIFY performanceChanged)
public:
    explicit AppSettings(QObject *parent = nullptr);
    QString theme() const;
    void setTheme(const QString &value);
    QString language() const;
    void setLanguage(const QString &value);
    QString performance() const;
    void setPerformance(const QString &value);
signals:
    void themeChanged();
    void languageChanged();
    void performanceChanged();
private:
    QSettings m_settings;
};
