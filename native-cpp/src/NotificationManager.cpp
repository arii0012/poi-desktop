#include "NotificationManager.h"
#include <QDateTime>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QUuid>
#include <QStringList>

NotificationManager::NotificationManager(QObject *parent)
    : QObject(parent), m_settings(QStringLiteral("CodeWall"), QStringLiteral("CodeWall3D")) {}

QJsonArray NotificationManager::readArray() const {
    const auto document = QJsonDocument::fromJson(
        m_settings.value(QStringLiteral("notifications/history")).toByteArray());
    return document.isArray() ? document.array() : QJsonArray{};
}

void NotificationManager::writeArray(const QJsonArray &items) {
    m_settings.setValue(QStringLiteral("notifications/history"),
                        QJsonDocument(items).toJson(QJsonDocument::Compact));
    emit notificationsChanged();
}

QVariantList NotificationManager::notifications() const {
    const QJsonArray items = readArray();
    QVariantList result;
    result.reserve(items.size());
    for (const QJsonValue &value : items) {
        if (!value.isObject()) continue;
        const QJsonObject item = value.toObject();
        result.append(QVariantMap{
            {QStringLiteral("id"), item.value(QStringLiteral("id")).toString()},
            {QStringLiteral("category"), item.value(QStringLiteral("category")).toString()},
            {QStringLiteral("title"), item.value(QStringLiteral("title")).toString()},
            {QStringLiteral("message"), item.value(QStringLiteral("message")).toString()},
            {QStringLiteral("time"), item.value(QStringLiteral("time")).toString()},
            {QStringLiteral("read"), item.value(QStringLiteral("read")).toBool()}
        });
    }
    return result;
}

int NotificationManager::unreadCount() const {
    int count = 0;
    for (const QJsonValue &value : readArray())
        if (value.isObject() && !value.toObject().value(QStringLiteral("read")).toBool())
            ++count;
    return count;
}

void NotificationManager::addNotification(const QString &category, const QString &title,
                                          const QString &message) {
    const QString cleanTitle = title.simplified().left(120);
    const QString cleanMessage = message.simplified().left(500);
    if (cleanTitle.isEmpty() || m_settings.value(QStringLiteral("productivity/quietMode"), false).toBool()) return;
    static const QStringList allowed{QStringLiteral("system"), QStringLiteral("wallpaper"),
                                     QStringLiteral("audio"), QStringLiteral("capture"),
                                     QStringLiteral("productivity"), QStringLiteral("info"),
                                     QStringLiteral("warning"), QStringLiteral("error")};
    const QString safeCategory = allowed.contains(category) ? category : QStringLiteral("info");
    QJsonArray items = readArray();
    items.prepend(QJsonObject{
        {QStringLiteral("id"), QUuid::createUuid().toString(QUuid::WithoutBraces)},
        {QStringLiteral("category"), safeCategory},
        {QStringLiteral("title"), cleanTitle},
        {QStringLiteral("message"), cleanMessage},
        {QStringLiteral("time"), QDateTime::currentDateTime().toString(Qt::ISODateWithMs)},
        {QStringLiteral("read"), false}
    });
    while (items.size() > 100) items.removeLast();
    writeArray(items);
}

void NotificationManager::markRead(const QString &id) {
    if (id.isEmpty()) return;
    QJsonArray items = readArray();
    bool changed = false;
    for (qsizetype i = 0; i < items.size(); ++i) {
        QJsonObject item = items.at(i).toObject();
        if (item.value(QStringLiteral("id")).toString() != id) continue;
        if (!item.value(QStringLiteral("read")).toBool()) {
            item.insert(QStringLiteral("read"), true);
            items.replace(i, item);
            changed = true;
        }
        break;
    }
    if (changed) writeArray(items);
}

void NotificationManager::markAllRead() {
    QJsonArray items = readArray();
    bool changed = false;
    for (qsizetype i = 0; i < items.size(); ++i) {
        QJsonObject item = items.at(i).toObject();
        if (!item.value(QStringLiteral("read")).toBool()) {
            item.insert(QStringLiteral("read"), true);
            items.replace(i, item);
            changed = true;
        }
    }
    if (changed) writeArray(items);
}

void NotificationManager::removeNotification(const QString &id) {
    if (id.isEmpty()) return;
    QJsonArray items = readArray();
    for (qsizetype i = 0; i < items.size(); ++i) {
        if (items.at(i).toObject().value(QStringLiteral("id")).toString() == id) {
            items.removeAt(i);
            writeArray(items);
            return;
        }
    }
}

void NotificationManager::clearAll() {
    if (!readArray().isEmpty()) writeArray(QJsonArray{});
}
