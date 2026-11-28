#pragma once

#include <QObject>
#include <QString>
#include <QNetworkAccessManager>

class UpdateChecker final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool checking READ checking NOTIFY changed)
    Q_PROPERTY(bool updateAvailable READ updateAvailable NOTIFY changed)
    Q_PROPERTY(QString latestVersion READ latestVersion NOTIFY changed)
    Q_PROPERTY(QString releaseUrl READ releaseUrl NOTIFY changed)
    Q_PROPERTY(QString status READ status NOTIFY changed)
public:
    explicit UpdateChecker(QObject *parent = nullptr);
    bool checking() const;
    bool updateAvailable() const;
    QString latestVersion() const;
    QString releaseUrl() const;
    QString status() const;
    Q_INVOKABLE void checkForUpdates();
    Q_INVOKABLE bool openReleasePage() const;
signals:
    void changed();
private:
    QNetworkAccessManager m_network;
    bool m_checking = false;
    bool m_updateAvailable = false;
    QString m_latestVersion;
    QString m_releaseUrl;
    QString m_status;
};
