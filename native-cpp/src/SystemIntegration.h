#pragma once

#include <QObject>
#include <QPointer>
#include <QSystemTrayIcon>
#include <QMenu>
#include <QTimer>

class QQuickWindow;

class SystemIntegration final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool trayAvailable READ trayAvailable NOTIFY trayAvailableChanged)
    Q_PROPERTY(bool autoStartEnabled READ autoStartEnabled NOTIFY autoStartChanged)
    Q_PROPERTY(QString autoStartError READ autoStartError NOTIFY autoStartErrorChanged)

public:
    explicit SystemIntegration(QObject *parent = nullptr);

    bool trayAvailable() const;
    bool autoStartEnabled() const;
    QString autoStartError() const;

    void setMainWindow(QQuickWindow *window);

    Q_INVOKABLE void setAutoStartEnabled(bool enabled);
    Q_INVOKABLE void showMainWindow();
    Q_INVOKABLE void quitApplication();
    Q_INVOKABLE void openWindowsSettings(const QString &page);

signals:
    void trayAvailableChanged();
    void autoStartChanged();
    void autoStartErrorChanged();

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
