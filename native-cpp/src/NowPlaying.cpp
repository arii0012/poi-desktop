#include "NowPlaying.h"
#include <QStringList>

NowPlaying::NowPlaying(QObject *parent) : QObject(parent) {
    connect(&m_timer, &QTimer::timeout, this, &NowPlaying::poll);
    m_processTimeout.setSingleShot(true);
    connect(&m_processTimeout, &QTimer::timeout, this, [this]() {
        if (m_process.state() == QProcess::NotRunning)
            return;
        m_processTimedOut = true;
        setTrack(false, {}, {});
        m_process.kill();
    });
    connect(&m_process, &QProcess::finished, this,
            [this](int, QProcess::ExitStatus) {
        m_processTimeout.stop();
        if (m_processTimedOut) {
            m_processTimedOut = false;
            return;
        }
        const QString output = QString::fromLocal8Bit(m_process.readAllStandardOutput()).trimmed();
        if (!output.startsWith(QStringLiteral("PLAYING|"))) {
            setTrack(false, {}, {});
            return;
        }
        const QStringList parts = output.split(QLatin1Char('|'));
        const QString artist = parts.size() > 1 ? parts.at(1).trimmed() : QString();
        const QString title = parts.size() > 2 ? parts.mid(2).join(QStringLiteral("|")).trimmed() : QString();
        setTrack(!title.isEmpty(), artist, title);
    });
    connect(&m_process, &QProcess::errorOccurred, this, [this](QProcess::ProcessError error) {
        if (error == QProcess::FailedToStart) {
            m_processTimeout.stop();
            m_processTimedOut = false;
            setTrack(false, {}, {});
        }
    });
    m_timer.setInterval(3000);
    poll();
    m_timer.start();
}

NowPlaying::~NowPlaying() {
    m_timer.stop();
    m_processTimeout.stop();
    if (m_process.state() != QProcess::NotRunning) {
        m_process.kill();
        m_process.waitForFinished(500);
    }
}

QString NowPlaying::title() const { return m_title; }
QString NowPlaying::artist() const { return m_artist; }
bool NowPlaying::playing() const { return m_playing; }

void NowPlaying::setTrack(bool playing, const QString &artist, const QString &title) {
    if (m_playing == playing && m_artist == artist && m_title == title)
        return;
    m_playing = playing;
    m_artist = artist;
    m_title = title;
    emit changed();
}

void NowPlaying::poll() {
#ifdef Q_OS_WIN
    if (m_process.state() != QProcess::NotRunning)
        return;
    const QString script = QStringLiteral(R"PS(
try {
  $p = Get-Process -ErrorAction SilentlyContinue | Where-Object {
    $_.MainWindowTitle -and $_.MainWindowTitle -match 'Spotify|Yandex|Chrome|Edge|Firefox|Music'
  } | Select-Object -First 1
  if ($p) {
    $t = [string]$p.MainWindowTitle
    if ($t -match '^(.*?)\s+-\s+(.*?)\s+-\s+Spotify$') {
      Write-Output ("PLAYING|" + $matches[1] + "|" + $matches[2])
    } elseif ($t -match '^(.*?)\s+-\s+(.*?)\s+-\s+Yandex Music$') {
      Write-Output ("PLAYING|" + $matches[1] + "|" + $matches[2])
    } else {
      Write-Output ("PLAYING||" + $t)
    }
  } else {
    Write-Output "NONE"
  }
} catch {
  Write-Output "NONE"
}
)PS");
    m_processTimedOut = false;
    m_process.start(QStringLiteral("powershell.exe"),
                    QStringList{QStringLiteral("-NoProfile"), QStringLiteral("-NonInteractive"),
                                QStringLiteral("-ExecutionPolicy"), QStringLiteral("Bypass"),
                                QStringLiteral("-Command"), script});
    m_processTimeout.start(10000);
#else
    setTrack(false, {}, {});
#endif
}
