#pragma once

#include <QObject>
#include <QPointer>
#include <QSystemTrayIcon>
#include <QMenu>

class QQuickWindow;

class SystemIntegration final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool trayAvailable READ trayAvailable NOTIFY trayAvailableChanged)
    Q_PROPERTY(bool autoStartEnabled READ autoStartEnabled NOTIFY autoStartChanged)

public:
    explicit SystemIntegration(QObject *parent = nullptr);

    bool trayAvailable() const;
    bool autoStartEnabled() const;

    void setMainWindow(QQuickWindow *window);

    Q_INVOKABLE void setAutoStartEnabled(bool enabled);
    Q_INVOKABLE void showMainWindow();
    Q_INVOKABLE void quitApplication();

signals:
    void trayAvailableChanged();
    void autoStartChanged();

private:
    void updateTrayAvailability();

    QPointer<QQuickWindow> m_window;
    QSystemTrayIcon m_tray;
    QMenu m_trayMenu;
    bool m_trayAvailable = false;
};
