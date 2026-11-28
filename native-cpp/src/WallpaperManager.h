#pragma once

#include <QObject>
#include <QPointer>
#include <QList>

class DisplayManager;
class QQmlEngine;
class QQuickWindow;
class QScreen;

class WallpaperManager final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool running READ running NOTIFY runningChanged)
    Q_PROPERTY(int activeWallpaperCount READ activeWallpaperCount NOTIFY runningChanged)
    Q_PROPERTY(bool paused READ paused NOTIFY pausedChanged)

public:
    explicit WallpaperManager(DisplayManager *displays, QQmlEngine *engine, QObject *parent = nullptr);
    ~WallpaperManager() override;
    bool running() const;
    int activeWallpaperCount() const;
    bool paused() const;

    Q_INVOKABLE bool startSelected();
    Q_INVOKABLE bool startAll();
    Q_INVOKABLE void stopAll();
    Q_INVOKABLE void setPaused(bool paused);

signals:
    void runningChanged();
    void pausedChanged();
    void operationFailed(const QString &reason);

private:
    bool startOnScreen(QScreen *screen);
    void stopWindow(QQuickWindow *window);

    DisplayManager *m_displays = nullptr;
    QQmlEngine *m_engine = nullptr;
    QList<QPointer<QQuickWindow>> m_windows;
    bool m_paused = false;
};
