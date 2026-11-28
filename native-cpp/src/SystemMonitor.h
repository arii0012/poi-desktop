#pragma once
#include <QObject>
#include <QTimer>
#include <QtGlobal>

class SystemMonitor final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool fullscreenAppActive READ fullscreenAppActive NOTIFY fullscreenAppActiveChanged)
    Q_PROPERTY(bool onBattery READ onBattery NOTIFY onBatteryChanged)
    Q_PROPERTY(qulonglong idleSeconds READ idleSeconds NOTIFY idleSecondsChanged)
public:
    explicit SystemMonitor(QObject *parent = nullptr);
    bool fullscreenAppActive() const;
    bool onBattery() const;
    qulonglong idleSeconds() const;
signals:
    void fullscreenAppActiveChanged();
    void onBatteryChanged();
    void idleSecondsChanged();
private slots:
    void poll();
private:
    QTimer m_timer;
    bool m_fullscreenAppActive = false;
    bool m_onBattery = false;
    qulonglong m_idleSeconds = 0;
};
