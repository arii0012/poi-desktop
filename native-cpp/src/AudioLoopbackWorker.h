#pragma once
#include <QThread>
#include <QByteArray>
#include <QString>
#include <atomic>

class AudioLoopbackWorker final : public QThread {
    Q_OBJECT
public:
    explicit AudioLoopbackWorker(QObject *parent = nullptr);
    void requestStop();
signals:
    void captureStarted(int sampleRate);
    void audioDataReady(const QByteArray &monoFloatSamples);
    void captureFailed(const QString &reason);
protected:
    void run() override;
private:
    std::atomic_bool m_stop{false};
};
