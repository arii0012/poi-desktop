#include "VideoCapture.h"

#include <QCapturableWindow>
#include <QFileDialog>
#include <QFileInfo>
#include <QGuiApplication>
#include <QMediaCaptureSession>
#include <QMediaFormat>
#include <QMediaRecorder>
#include <QUrl>
#include <QWindowCapture>

VideoCapture::VideoCapture(QObject *parent) : QObject(parent) {
    m_session = new QMediaCaptureSession(this);
    m_recorder = new QMediaRecorder(this);
    m_windowCapture = new QWindowCapture(this);
    m_session->setWindowCapture(m_windowCapture);
    m_session->setRecorder(m_recorder);

    connect(m_recorder, &QMediaRecorder::recorderStateChanged, this,
            [this](QMediaRecorder::RecorderState) { emit recordingChanged(); });
    connect(m_recorder, &QMediaRecorder::errorOccurred, this,
            [this](QMediaRecorder::Error, const QString &message) {
        setError(message);
        if (m_recorder && m_recorder->recorderState() != QMediaRecorder::StoppedState)
            m_recorder->stop();
        if (m_windowCapture)
            m_windowCapture->stop();
        emit recordingChanged();
    });
    connect(m_windowCapture, &QWindowCapture::errorOccurred, this,
            [this](QWindowCapture::Error, const QString &message) {
        setError(message);
        // A failed capture source cannot produce a valid recording. Stop both
        // sides so the UI never reports an apparently active, empty recording.
        if (m_recorder && m_recorder->recorderState() != QMediaRecorder::StoppedState)
            m_recorder->stop();
        if (m_windowCapture)
            m_windowCapture->stop();
        emit recordingChanged();
    });
    connect(m_recorder, &QMediaRecorder::actualLocationChanged, this,
            [this](const QUrl &location) {
        const QString path = location.toLocalFile();
        if (m_outputLocation != path) {
            m_outputLocation = path;
            emit outputLocationChanged();
        }
    });
}

bool VideoCapture::recording() const {
    return m_recorder && m_recorder->recorderState() == QMediaRecorder::RecordingState;
}

QString VideoCapture::error() const { return m_error; }
QString VideoCapture::outputLocation() const { return m_outputLocation; }

void VideoCapture::setError(const QString &message) {
    if (m_error == message)
        return;
    m_error = message;
    emit errorChanged();
}

bool VideoCapture::startRecording() {
    if (!m_recorder || !m_windowCapture) {
        setError(tr("The video capture components are not available."));
        return false;
    }
    if (m_recorder->recorderState() != QMediaRecorder::StoppedState)
        return m_recorder->recorderState() == QMediaRecorder::RecordingState;

    setError({});
    const QString fileName = QFileDialog::getSaveFileName(
        nullptr, tr("Export scene video"), QStringLiteral("CodeWall-scene.webm"),
        tr("WebM video (*.webm)")
    );
    if (fileName.isEmpty())
        return false;

    const QString output = fileName.endsWith(QStringLiteral(".webm"), Qt::CaseInsensitive)
        ? fileName : fileName + QStringLiteral(".webm");

    QMediaFormat format(QMediaFormat::WebM);
    format.setVideoCodec(QMediaFormat::VideoCodec::VP8);
    if (!format.isSupported(QMediaFormat::Encode)) {
        setError(tr("WebM/VP8 encoding is not available in the installed Qt Multimedia backend."));
        return false;
    }

    const QList<QCapturableWindow> windows = QWindowCapture::capturableWindows();
    QCapturableWindow target;
    for (const QCapturableWindow &window : windows) {
        if (window.description().contains(QStringLiteral("CodeWall 3D"), Qt::CaseInsensitive)) {
            target = window;
            break;
        }
    }
    if (!target.isValid()) {
        setError(tr("The CodeWall window is not available for capture. Check the Windows capture backend."));
        return false;
    }

    m_windowCapture->stop();
    m_windowCapture->setWindow(target);
    m_recorder->setMediaFormat(format);
    m_recorder->setOutputLocation(QUrl::fromLocalFile(output));
    m_recorder->setQuality(QMediaRecorder::HighQuality);
    m_recorder->setVideoBitRate(6000000);
    m_recorder->setVideoFrameRate(30);

    m_windowCapture->start();
    m_recorder->record();
    if (m_recorder->error() != QMediaRecorder::NoError) {
        setError(m_recorder->errorString());
        m_windowCapture->stop();
        return false;
    }

    m_outputLocation = output;
    emit outputLocationChanged();
    emit recordingChanged();
    return true;
}

void VideoCapture::stopRecording() {
    if (!m_recorder || m_recorder->recorderState() == QMediaRecorder::StoppedState)
        return;
    m_recorder->stop();
    m_windowCapture->stop();
    emit recordingChanged();
}
