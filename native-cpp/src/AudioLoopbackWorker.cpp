#include "AudioLoopbackWorker.h"
#ifdef Q_OS_WIN
#include <windows.h>
#include <audioclient.h>
#include <mmdeviceapi.h>
#include <mmreg.h>
#include <ksmedia.h>
#include <objbase.h>
#endif
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <vector>

AudioLoopbackWorker::AudioLoopbackWorker(QObject *parent) : QThread(parent) {}
void AudioLoopbackWorker::requestStop() { m_stop.store(true, std::memory_order_relaxed); }

void AudioLoopbackWorker::run() {
#ifndef Q_OS_WIN
    emit captureFailed(tr("WASAPI loopback capture is available only on Windows."));
#else
    const HRESULT comResult = CoInitializeEx(nullptr, COINIT_MULTITHREADED);
    const bool uninitialize = SUCCEEDED(comResult);
    if (FAILED(comResult) && comResult != RPC_E_CHANGED_MODE) {
        emit captureFailed(tr("Could not initialize COM for audio capture."));
        return;
    }
    IMMDeviceEnumerator *enumerator = nullptr;
    IMMDevice *device = nullptr;
    IAudioClient *client = nullptr;
    IAudioCaptureClient *capture = nullptr;
    WAVEFORMATEX *format = nullptr;
    bool started = false;
    auto cleanup = [&]() {
        if (started && client) client->Stop();
        if (capture) capture->Release();
        if (client) client->Release();
        if (device) device->Release();
        if (enumerator) enumerator->Release();
        if (format) CoTaskMemFree(format);
        if (uninitialize) CoUninitialize();
    };
    auto fail = [&](const QString &message) { emit captureFailed(message); cleanup(); };

    HRESULT hr = CoCreateInstance(__uuidof(MMDeviceEnumerator), nullptr, CLSCTX_ALL,
                                  __uuidof(IMMDeviceEnumerator),
                                  reinterpret_cast<void **>(&enumerator));
    if (FAILED(hr)) { fail(tr("Could not create the Windows audio device enumerator.")); return; }
    hr = enumerator->GetDefaultAudioEndpoint(eRender, eConsole, &device);
    if (FAILED(hr)) { fail(tr("No default Windows playback device is available.")); return; }
    hr = device->Activate(__uuidof(IAudioClient), CLSCTX_ALL, nullptr,
                          reinterpret_cast<void **>(&client));
    if (FAILED(hr)) { fail(tr("Could not activate the playback audio client.")); return; }
    hr = client->GetMixFormat(&format);
    if (FAILED(hr) || !format || !format->nChannels || !format->nBlockAlign) {
        fail(tr("The playback device returned an invalid audio format.")); return;
    }

    bool isFloat = format->wFormatTag == WAVE_FORMAT_IEEE_FLOAT;
    bool isPcm = format->wFormatTag == WAVE_FORMAT_PCM;
    if (format->wFormatTag == WAVE_FORMAT_EXTENSIBLE &&
        format->cbSize >= sizeof(WAVEFORMATEXTENSIBLE) - sizeof(WAVEFORMATEX)) {
        const auto *ext = reinterpret_cast<const WAVEFORMATEXTENSIBLE *>(format);
        isFloat = IsEqualGUID(ext->SubFormat, KSDATAFORMAT_SUBTYPE_IEEE_FLOAT);
        isPcm = IsEqualGUID(ext->SubFormat, KSDATAFORMAT_SUBTYPE_PCM);
    }
    const int bits = format->wBitsPerSample;
    if (!((isFloat && bits == 32) ||
          (isPcm && (bits == 8 || bits == 16 || bits == 24 || bits == 32)))) {
        fail(tr("The playback device sample format is not supported.")); return;
    }
    const int bytesPerSample = bits / 8;
    if (format->nBlockAlign < format->nChannels * bytesPerSample) {
        fail(tr("The playback device returned an inconsistent audio frame size.")); return;
    }

    hr = client->Initialize(AUDCLNT_SHAREMODE_SHARED, AUDCLNT_STREAMFLAGS_LOOPBACK,
                            1000000, 0, format, nullptr);
    if (FAILED(hr)) { fail(tr("Could not initialize WASAPI loopback capture.")); return; }
    hr = client->GetService(__uuidof(IAudioCaptureClient), reinterpret_cast<void **>(&capture));
    if (FAILED(hr)) { fail(tr("Could not access the WASAPI capture buffer.")); return; }
    hr = client->Start();
    if (FAILED(hr)) { fail(tr("Could not start WASAPI loopback capture.")); return; }
    started = true;
    emit captureStarted(static_cast<int>(format->nSamplesPerSec));

    const int channels = static_cast<int>(format->nChannels);
    const int bytesPerFrame = static_cast<int>(format->nBlockAlign);
    while (!m_stop.load(std::memory_order_relaxed)) {
        UINT32 packetFrames = 0;
        hr = capture->GetNextPacketSize(&packetFrames);
        if (FAILED(hr)) { emit captureFailed(tr("WASAPI lost the playback stream.")); break; }
        if (!packetFrames) { QThread::msleep(5); continue; }
        while (packetFrames && !m_stop.load(std::memory_order_relaxed)) {
            BYTE *buffer = nullptr;
            UINT32 frames = 0;
            DWORD flags = 0;
            hr = capture->GetBuffer(&buffer, &frames, &flags, nullptr, nullptr);
            if (FAILED(hr)) { emit captureFailed(tr("Could not read the WASAPI buffer.")); m_stop = true; break; }
            std::vector<float> mono(frames, 0.0f);
            if (!(flags & AUDCLNT_BUFFERFLAGS_SILENT) && !buffer) {
                const HRESULT releaseResult = capture->ReleaseBuffer(frames);
                if (FAILED(releaseResult))
                    emit captureFailed(tr("Could not release the invalid WASAPI capture buffer."));
                else
                    emit captureFailed(tr("WASAPI returned an empty buffer for a non-silent packet."));
                m_stop = true;
                break;
            }
            if (!(flags & AUDCLNT_BUFFERFLAGS_SILENT)) {
                for (UINT32 f = 0; f < frames; ++f) {
                    double sum = 0.0;
                    const BYTE *frame = buffer + static_cast<size_t>(f) * bytesPerFrame;
                    for (int ch = 0; ch < channels; ++ch) {
                        const char *src = reinterpret_cast<const char *>(frame + static_cast<size_t>(ch) * bytesPerSample);
                        float sample = 0.0f;
                        if (isFloat) std::memcpy(&sample, src, sizeof(float));
                        else if (bits == 16) {
                            std::int16_t v = 0; std::memcpy(&v, src, sizeof(v));
                            sample = static_cast<float>(v) / 32768.0f;
                        } else if (bits == 24) {
                            const auto *bytes = reinterpret_cast<const unsigned char *>(src);
                            std::int32_t v = static_cast<std::int32_t>(bytes[0]) |
                                             (static_cast<std::int32_t>(bytes[1]) << 8) |
                                             (static_cast<std::int32_t>(bytes[2]) << 16);
                            if (v & 0x00800000)
                                v |= static_cast<std::int32_t>(0xFF000000);
                            sample = static_cast<float>(static_cast<double>(v) / 8388608.0);
                        } else if (bits == 32) {
                            std::int32_t v = 0; std::memcpy(&v, src, sizeof(v));
                            sample = static_cast<float>(static_cast<double>(v) / 2147483648.0);
                        } else {
                            sample = (static_cast<float>(static_cast<unsigned char>(*src)) - 128.0f) / 128.0f;
                        }
                        if (!std::isfinite(sample))
                            sample = 0.0f;
                        sum += std::clamp(sample, -1.0f, 1.0f);
                    }
                    mono[f] = static_cast<float>(sum / channels);
                }
            }
            const QByteArray data(reinterpret_cast<const char *>(mono.data()),
                                  static_cast<qsizetype>(mono.size() * sizeof(float)));
            emit audioDataReady(data);
            hr = capture->ReleaseBuffer(frames);
            if (FAILED(hr)) {
                emit captureFailed(tr("Could not release the WASAPI capture buffer."));
                m_stop = true;
                break;
            }
            hr = capture->GetNextPacketSize(&packetFrames);
            if (FAILED(hr)) { emit captureFailed(tr("Could not query the next WASAPI packet.")); m_stop = true; break; }
        }
    }
    cleanup();
#endif
}
