#include "AudioReactive.h"
#include "AudioLoopbackWorker.h"

#include <QAudioDevice>
#include <QAudioSource>
#include <QIODevice>
#include <QMediaDevices>
#include <QtMath>
#include <cstring>
#include <cmath>
#include <array>
#include <algorithm>
#include <complex>

namespace {
constexpr double Pi = 3.14159265358979323846;
constexpr int WindowSize = 512;
constexpr int HopSize = 256;
}

AudioReactive::AudioReactive(QObject *parent) : QObject(parent) {}
AudioReactive::~AudioReactive() { stop(); }

bool AudioReactive::active() const { return m_active; }
double AudioReactive::bass() const { return m_bass; }
double AudioReactive::mid() const { return m_mid; }
double AudioReactive::high() const { return m_high; }
double AudioReactive::average() const { return (m_bass + m_mid + m_high) / 3.0; }
QString AudioReactive::error() const { return m_error; }

bool AudioReactive::start() {
    stop();
    const QAudioDevice device = QMediaDevices::defaultAudioInput();
    if (device.isNull()) {
        m_error = tr("No audio input device is available.");
        emit errorChanged();
        return false;
    }

    m_format = device.preferredFormat();
    if (!m_format.isValid() || m_format.bytesPerFrame() <= 0 ||
        m_format.sampleRate() <= 0 || m_format.channelCount() <= 0) {
        m_error = tr("The selected audio input format is not supported.");
        emit errorChanged();
        return false;
    }

    m_source = new QAudioSource(device, m_format, this);
    m_input = m_source->start();
    if (!m_input) {
        m_error = tr("Could not start the audio input stream.");
        delete m_source;
        m_source = nullptr;
        emit errorChanged();
        return false;
    }

    m_samples.clear();
    m_pendingAudioBytes.clear();
    connect(m_input, &QIODevice::readyRead, this, &AudioReactive::readInput);
    connect(m_source, &QAudioSource::stateChanged, this, [this](QAudio::State state) {
        if (state != QAudio::StoppedState || !m_source ||
            m_source->error() == QAudio::NoError || !m_active)
            return;

        // A device can disappear or fail after start() has succeeded. Do not
        // leave the UI showing an active analyser with permanently stale levels.
        m_input = nullptr;
        m_samples.clear();
        m_pendingAudioBytes.clear();
        m_active = false;
        const bool hadLevels = m_bass != 0.0 || m_mid != 0.0 || m_high != 0.0;
        m_bass = m_mid = m_high = 0.0;
        m_error = tr("Audio input stopped unexpectedly (device error %1).")
                      .arg(static_cast<int>(m_source->error()));
        emit activeChanged();
        if (hadLevels)
            emit levelsChanged();
        emit errorChanged();
    });
    m_error.clear();
    m_active = true;
    emit errorChanged();
    emit activeChanged();
    return true;
}

bool AudioReactive::startLoopback() {
    stop();
    m_error.clear();
    emit errorChanged();
#ifdef Q_OS_WIN
    m_loopback = new AudioLoopbackWorker(this);
    connect(m_loopback, &AudioLoopbackWorker::captureStarted, this, [this](int sampleRate) {
        m_format = QAudioFormat();
        m_format.setSampleRate(sampleRate);
        m_format.setChannelCount(1);
        m_format.setSampleFormat(QAudioFormat::Float);
        m_samples.clear();
        m_pendingAudioBytes.clear();
        if (!m_active) { m_active = true; emit activeChanged(); }
        m_error.clear();
        emit errorChanged();
    });
    connect(m_loopback, &AudioLoopbackWorker::audioDataReady, this,
            [this](const QByteArray &bytes) { appendLoopbackSamples(bytes); });
    connect(m_loopback, &AudioLoopbackWorker::captureFailed, this, [this](const QString &reason) {
        m_error = reason;
        const bool wasActive = m_active;
        const bool hadLevels = m_bass != 0.0 || m_mid != 0.0 || m_high != 0.0;
        m_active = false;
        m_bass = m_mid = m_high = 0.0;
        if (wasActive) emit activeChanged();
        if (hadLevels) emit levelsChanged();
        emit errorChanged();
    });
    m_loopback->start();
    return true;
#else
    m_error = tr("WASAPI loopback capture is available only on Windows.");
    emit errorChanged();
    return false;
#endif
}

void AudioReactive::stop() {
    if (m_loopback) {
        m_loopback->requestStop();
        m_loopback->wait();
        delete m_loopback;
        m_loopback = nullptr;
    }
    if (m_source) {
        m_source->stop();
        delete m_source;
        m_source = nullptr;
        m_input = nullptr;
    }
    const bool wasActive = m_active;
    const bool hadLevels = m_bass != 0.0 || m_mid != 0.0 || m_high != 0.0;
    m_active = false;
    m_samples.clear();
    m_pendingAudioBytes.clear();
    m_bass = m_mid = m_high = 0.0;
    if (wasActive) emit activeChanged();
    if (wasActive || hadLevels) emit levelsChanged();
}

void AudioReactive::appendLoopbackSamples(const QByteArray &bytes) {
    if (!m_active || bytes.size() < static_cast<qsizetype>(sizeof(float)))
        return;
    const qsizetype count = bytes.size() / static_cast<qsizetype>(sizeof(float));
    for (qsizetype i = 0; i < count; ++i) {
        float sample = 0.0f;
        std::memcpy(&sample, bytes.constData() + i * static_cast<qsizetype>(sizeof(float)), sizeof(float));
        if (!std::isfinite(sample))
            sample = 0.0f;
        m_samples.append(qBound(-1.0f, sample, 1.0f));
    }
    while (m_samples.size() >= WindowSize) {
        analyzeWindow();
        m_samples.remove(0, HopSize);
    }
}

float AudioReactive::decodeSample(const char *data) const {
    switch (m_format.sampleFormat()) {
    case QAudioFormat::UInt8: {
        const auto value = static_cast<unsigned char>(*data);
        return (static_cast<float>(value) - 128.0f) / 128.0f;
    }
    case QAudioFormat::Int16: {
        qint16 value = 0;
        std::memcpy(&value, data, sizeof(value));
        return static_cast<float>(value) / 32768.0f;
    }
    case QAudioFormat::Int32: {
        qint32 value = 0;
        std::memcpy(&value, data, sizeof(value));
        return static_cast<float>(value) / 2147483648.0f;
    }
    case QAudioFormat::Float: {
        float value = 0.0f;
        std::memcpy(&value, data, sizeof(value));
        if (!std::isfinite(value))
            return 0.0f;
        return qBound(-1.0f, value, 1.0f);
    }
    default:
        return 0.0f;
    }
}

void AudioReactive::readInput() {
    if (!m_input)
        return;

    m_pendingAudioBytes.append(m_input->readAll());
    const int sampleBytes = m_format.bytesPerSample();
    const int frameBytes = m_format.bytesPerFrame();
    if (sampleBytes <= 0 || frameBytes <= 0)
        return;

    const qsizetype completeBytes =
        m_pendingAudioBytes.size() - (m_pendingAudioBytes.size() % frameBytes);
    for (qsizetype offset = 0; offset < completeBytes; offset += frameBytes) {
        float sample = 0.0f;
        for (int channel = 0; channel < m_format.channelCount(); ++channel)
            sample += decodeSample(m_pendingAudioBytes.constData() + offset + channel * sampleBytes);
        m_samples.append(sample / m_format.channelCount());
    }
    if (completeBytes > 0)
        m_pendingAudioBytes.remove(0, completeBytes);

    while (m_samples.size() >= WindowSize) {
        analyzeWindow();
        m_samples.remove(0, HopSize);
    }
}

void AudioReactive::analyzeWindow() {
    using Complex = std::complex<double>;
    std::array<Complex, WindowSize> spectrum{};

    for (int i = 0; i < WindowSize; ++i) {
        const double window = 0.5 - 0.5 * std::cos(2.0 * Pi * i / (WindowSize - 1));
        spectrum[static_cast<size_t>(i)] = Complex(m_samples.at(i) * window, 0.0);
    }

    for (int i = 1, j = 0; i < WindowSize; ++i) {
        int bit = WindowSize >> 1;
        for (; j & bit; bit >>= 1)
            j ^= bit;
        j ^= bit;
        if (i < j)
            std::swap(spectrum[static_cast<size_t>(i)], spectrum[static_cast<size_t>(j)]);
    }

    for (int length = 2; length <= WindowSize; length <<= 1) {
        const double angle = -2.0 * Pi / length;
        const Complex step(std::cos(angle), std::sin(angle));
        for (int offset = 0; offset < WindowSize; offset += length) {
            Complex factor(1.0, 0.0);
            for (int j = 0; j < length / 2; ++j) {
                const Complex even = spectrum[static_cast<size_t>(offset + j)];
                const Complex odd = spectrum[static_cast<size_t>(offset + j + length / 2)] * factor;
                spectrum[static_cast<size_t>(offset + j)] = even + odd;
                spectrum[static_cast<size_t>(offset + j + length / 2)] = even - odd;
                factor *= step;
            }
        }
    }

    double bands[3] = {0.0, 0.0, 0.0};
    int counts[3] = {0, 0, 0};
    for (int bin = 1; bin < WindowSize / 2; ++bin) {
        const double frequency = static_cast<double>(bin) * m_format.sampleRate() / WindowSize;
        const int band = frequency < 250.0 ? 0 : frequency < 2000.0 ? 1 : 2;
        const double magnitude = std::abs(spectrum[static_cast<size_t>(bin)]) / (WindowSize * 0.25);
        bands[band] += qBound(0.0, magnitude, 1.0);
        ++counts[band];
    }

    for (int i = 0; i < 3; ++i)
        if (counts[i] > 0)
            bands[i] = qBound(0.0, bands[i] / counts[i] * 5.0, 1.0);

    constexpr double smoothing = 0.28;
    m_bass += (bands[0] - m_bass) * smoothing;
    m_mid += (bands[1] - m_mid) * smoothing;
    m_high += (bands[2] - m_high) * smoothing;
    emit levelsChanged();
}
