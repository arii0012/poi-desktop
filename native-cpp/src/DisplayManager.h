#pragma once

#include <QObject>
#include <QPointer>
#include <QVariantList>

class QScreen;

class DisplayManager final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList screens READ screens NOTIFY screensChanged)
    Q_PROPERTY(int activeScreenIndex READ activeScreenIndex WRITE setActiveScreenIndex NOTIFY activeScreenChanged)
    Q_PROPERTY(int screenCount READ screenCount NOTIFY screensChanged)
public:
    explicit DisplayManager(QObject *parent = nullptr);
    QVariantList screens() const;
    int activeScreenIndex() const;
    void setActiveScreenIndex(int index);
    int screenCount() const;
    Q_INVOKABLE void refresh();
signals:
    void screensChanged();
    void activeScreenChanged();
private:
    QPointer<QScreen> m_activeScreen;
};
