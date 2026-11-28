#pragma once

#include <QObject>
#include <QAudioFormat>
#include <QByteArray>
#include <QVector>
#include <QString>

class QAudioSource;
class QIODevice;
class AudioLoopbackWorker;

class AudioReactive final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool active READ active NOTIFY activeChanged)
    Q_PROPERTY(double bass READ bass NOTIFY levelsChanged)
    Q_PROPERTY(double mid READ mid NOTIFY levelsChanged)
    Q_PROPERTY(double high READ high NOTIFY levelsChanged)
    Q_PROPERTY(double average READ average NOTIFY levelsChanged)
    Q_PROPERTY(QString error READ error NOTIFY errorChanged)

public:
    explicit AudioReactive(QObject *parent = nullptr);
    ~AudioReactive() override;

    bool active() const;
    double bass() const;
    double mid() const;
    double high() const;
    double average() const;
    QString error() const;

    Q_INVOKABLE bool start();
    Q_INVOKABLE bool startLoopback();
    Q_INVOKABLE void stop();

signals:
    void activeChanged();
    void levelsChanged();
    void errorChanged();

private:
    void readInput();
    void appendLoopbackSamples(const QByteArray &bytes);
    float decodeSample(const char *data) const;
    void analyzeWindow();

    QAudioSource *m_source = nullptr;
    QIODevice *m_input = nullptr;
    AudioLoopbackWorker *m_loopback = nullptr;
    QAudioFormat m_format;
    QVector<float> m_samples;
    QByteArray m_pendingAudioBytes;
    bool m_active = false;
    double m_bass = 0.0;
    double m_mid = 0.0;
    double m_high = 0.0;
    QString m_error;
};
