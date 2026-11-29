#include "UpdateChecker.h"

#include <QCoreApplication>

#include <QDesktopServices>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QUrl>
#include <QRegularExpression>
#include <QVersionNumber>

UpdateChecker::UpdateChecker(QObject *parent) : QObject(parent) {}

bool UpdateChecker::checking() const { return m_checking; }
bool UpdateChecker::updateAvailable() const { return m_updateAvailable; }
QString UpdateChecker::latestVersion() const { return m_latestVersion; }
QString UpdateChecker::releaseUrl() const { return m_releaseUrl; }
QString UpdateChecker::status() const { return m_status; }

void UpdateChecker::checkForUpdates() {
    if (m_checking)
        return;
    m_checking = true;
    m_status = tr("Проверяем релизы poidester…");
    emit changed();

    QNetworkRequest request(QUrl(QStringLiteral("https://api.github.com/repos/arii0012/poi-desktop/releases?per_page=30")));
    request.setHeader(QNetworkRequest::UserAgentHeader, QStringLiteral("poidester-update-checker"));
    request.setRawHeader("Accept", "application/vnd.github+json");
    request.setTransferTimeout(12000);
    QNetworkReply *reply = m_network.get(request);
    connect(reply, &QNetworkReply::finished, this, [this, reply]() {
        const auto finish = [this]() {
            m_checking = false;
            emit changed();
        };
        if (reply->error() != QNetworkReply::NoError) {
            m_status = tr("Не удалось проверить обновления: %1").arg(reply->errorString());
            reply->deleteLater();
            finish();
            return;
        }

        QJsonParseError parseError;
        const QJsonDocument document = QJsonDocument::fromJson(reply->readAll(), &parseError);
        reply->deleteLater();
        if (parseError.error != QJsonParseError::NoError || !document.isArray()) {
            m_status = tr("GitHub вернул некорректный ответ.");
            finish();
            return;
        }

        QJsonObject latest;
        for (const QJsonValue &value : document.array()) {
            if (!value.isObject())
                continue;
            const QJsonObject release = value.toObject();
            if (release.value(QStringLiteral("draft")).toBool())
                continue;
            const QString name = release.value(QStringLiteral("name")).toString();
            const QString tag = release.value(QStringLiteral("tag_name")).toString();
            if (name.startsWith(QStringLiteral("poidester"), Qt::CaseInsensitive) ||
                tag.startsWith(QStringLiteral("poidester"), Qt::CaseInsensitive)) {
                latest = release;
                break;
            }
        }

        if (latest.isEmpty()) {
            m_updateAvailable = false;
            m_latestVersion.clear();
            m_releaseUrl.clear();
            m_status = tr("Пока нет опубликованных релизов poidester. Проверка будет доступна после первого релиза.");
            finish();
            return;
        }

        m_latestVersion = latest.value(QStringLiteral("tag_name")).toString();
        m_releaseUrl = latest.value(QStringLiteral("html_url")).toString();
        const QRegularExpression versionPattern(QStringLiteral(R"((\\d+(?:\\.\\d+){1,3}))"));
        const QRegularExpressionMatch latestMatch = versionPattern.match(m_latestVersion);
        const QVersionNumber latestVersion = latestMatch.hasMatch()
            ? QVersionNumber::fromString(latestMatch.captured(1)) : QVersionNumber();
        const QVersionNumber currentVersion = QVersionNumber::fromString(QCoreApplication::applicationVersion());
        if (latestVersion.isNull() || currentVersion.isNull()) {
            m_updateAvailable = false;
            m_status = tr("Не удалось распознать номер версии релиза.");
            finish();
            return;
        }
        m_updateAvailable = QVersionNumber::compare(latestVersion, currentVersion) > 0;
        m_status = m_updateAvailable
            ? tr("Доступен релиз %1").arg(m_latestVersion)
            : tr("Установлена последняя версия poidester.");
        finish();
    });
}

bool UpdateChecker::openReleasePage() const {
    const QUrl url(m_releaseUrl);
    if (!url.isValid() || url.scheme() != QStringLiteral("https") ||
        url.host() != QStringLiteral("github.com"))
        return false;
    return QDesktopServices::openUrl(url);
}
