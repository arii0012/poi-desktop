#pragma once
#include <QObject>
#include <QProcess>
#include <QTimer>

class NowPlaying final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString title READ title NOTIFY changed)
    Q_PROPERTY(QString artist READ artist NOTIFY changed)
    Q_PROPERTY(bool playing READ playing NOTIFY changed)
public:
    explicit NowPlaying(QObject *parent = nullptr);
    ~NowPlaying() override;
    QString title() const;
    QString artist() const;
    bool playing() const;
signals:
    void changed();
private:
    void poll();
    void setTrack(bool playing, const QString &artist, const QString &title);
    QProcess m_process;
    QTimer m_timer;
    QTimer m_processTimeout;
    QString m_title;
    QString m_artist;
    bool m_playing = false;
    bool m_processTimedOut = false;
};
