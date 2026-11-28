#pragma once

#include <QObject>
#include <QPointer>
#include <QSystemTrayIcon>
#include <QMenu>
#include <QTimer>
#include <QVariantList>

class QQuickWindow;

class SystemIntegration final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool trayAvailable READ trayAvailable NOTIFY trayAvailableChanged)
    Q_PROPERTY(bool autoStartEnabled READ autoStartEnabled NOTIFY autoStartChanged)
    Q_PROPERTY(QString autoStartError READ autoStartError NOTIFY autoStartErrorChanged)
    Q_PROPERTY(QVariantList desktopApplications READ desktopApplications NOTIFY desktopApplicationsChanged)
    Q_PROPERTY(QVariantList allDesktopApplications READ allDesktopApplications NOTIFY desktopApplicationsChanged)

public:
    explicit SystemIntegration(QObject *parent = nullptr);

    bool trayAvailable() const;
    bool autoStartEnabled() const;
    QString autoStartError() const;
    QVariantList desktopApplications() const;
    QVariantList allDesktopApplications() const;

    void setMainWindow(QQuickWindow *window);

    Q_INVOKABLE void setAutoStartEnabled(bool enabled);
    Q_INVOKABLE void showMainWindow();
    Q_INVOKABLE void quitApplication();
    Q_INVOKABLE void openWindowsSettings(const QString &page);
    Q_INVOKABLE bool launchDesktopApplication(const QString &shortcutPath);
    Q_INVOKABLE void setDesktopApplicationVisible(const QString &shortcutPath, bool visible);
    Q_INVOKABLE bool addDesktopShortcut(const QString &shortcutPath);
    Q_INVOKABLE bool removeDesktopShortcut(const QString &shortcutPath);

signals:
    void trayAvailableChanged();
    void autoStartChanged();
    void autoStartErrorChanged();
    void desktopApplicationsChanged();

private:
    void updateTrayAvailability();
    void setAutoStartError(const QString &message);

    QPointer<QQuickWindow> m_window;
    QSystemTrayIcon m_tray;
    QMenu m_trayMenu;
    QTimer m_trayCheckTimer;
    bool m_trayAvailable = false;
    QString m_autoStartError;
};
