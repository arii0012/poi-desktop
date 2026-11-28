#pragma once
#include <QObject>
#include <QString>

class QMediaCaptureSession;
class QMediaRecorder;
class QWindowCapture;

class VideoCapture final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool recording READ recording NOTIFY recordingChanged)
    Q_PROPERTY(QString error READ error NOTIFY errorChanged)
    Q_PROPERTY(QString outputLocation READ outputLocation NOTIFY outputLocationChanged)
public:
    explicit VideoCapture(QObject *parent = nullptr);
    bool recording() const;
    QString error() const;
    QString outputLocation() const;
    Q_INVOKABLE bool startRecording();
    Q_INVOKABLE void stopRecording();

signals:
    void recordingChanged();
    void errorChanged();
    void outputLocationChanged();

private:
    void setError(const QString &message);
    QMediaCaptureSession *m_session = nullptr;
    QMediaRecorder *m_recorder = nullptr;
    QWindowCapture *m_windowCapture = nullptr;
    QString m_error;
    QString m_outputLocation;
};
