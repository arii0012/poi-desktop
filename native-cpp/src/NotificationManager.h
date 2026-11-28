#pragma once
#include <QObject>
#include <QSettings>
#include <QJsonArray>
#include <QStringList>
#include <QVariantList>

class NotificationManager final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList notifications READ notifications NOTIFY notificationsChanged)
    Q_PROPERTY(int unreadCount READ unreadCount NOTIFY notificationsChanged)
public:
    explicit NotificationManager(QObject *parent = nullptr);
    QVariantList notifications() const;
    int unreadCount() const;
    Q_INVOKABLE void addNotification(const QString &category, const QString &title, const QString &message);
    Q_INVOKABLE void markRead(const QString &id);
    Q_INVOKABLE void markAllRead();
    Q_INVOKABLE void removeNotification(const QString &id);
    Q_INVOKABLE void clearAll();
signals:
    void notificationsChanged();
private:
    QJsonArray readArray() const;
    void writeArray(const QJsonArray &items);
    QSettings m_settings;
};
