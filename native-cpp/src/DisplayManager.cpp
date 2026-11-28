#include "DisplayManager.h"

#include <QGuiApplication>
#include <QScreen>
#include <QRect>

DisplayManager::DisplayManager(QObject *parent) : QObject(parent) {
    QGuiApplication *application = qGuiApp;

    const auto watchScreen = [this](QScreen *screen) {
        if (!screen)
            return;
        connect(screen, &QScreen::geometryChanged, this,
                [this](const QRect &) { refresh(); });
        connect(screen, &QScreen::logicalDotsPerInchChanged, this,
                [this](qreal) { refresh(); });
    };

    for (QScreen *screen : application->screens())
        watchScreen(screen);

    connect(application, &QGuiApplication::screenAdded, this,
            [this, watchScreen](QScreen *screen) {
                watchScreen(screen);
                refresh();
            });
    connect(application, &QGuiApplication::screenRemoved, this,
            [this](QScreen *) { refresh(); });
    refresh();
}

QVariantList DisplayManager::screens() const {
    QVariantList result;
    const auto availableScreens = QGuiApplication::screens();
    QScreen *primary = QGuiApplication::primaryScreen();

    for (qsizetype index = 0; index < availableScreens.size(); ++index) {
        QScreen *screen = availableScreens.at(index);
        const QRect geometry = screen->geometry();
        QVariantMap item;
        item.insert("index", static_cast<int>(index));
        item.insert("name", screen->name());
        item.insert("manufacturer", screen->manufacturer());
        item.insert("model", screen->model());
        item.insert("resolution", QStringLiteral("%1 × %2").arg(geometry.width()).arg(geometry.height()));
        item.insert("geometry", QStringLiteral("%1, %2  •  %3 × %4")
                    .arg(geometry.x()).arg(geometry.y()).arg(geometry.width()).arg(geometry.height()));
        item.insert("primary", screen == primary);
        item.insert("devicePixelRatio", screen->devicePixelRatio());
        result.append(item);
    }
    return result;
}

int DisplayManager::activeScreenIndex() const {
    return m_activeScreenIndex;
}

void DisplayManager::setActiveScreenIndex(int index) {
    const int count = QGuiApplication::screens().size();
    if (count <= 0) index = 0;
    else index = qBound(0, index, count - 1);
    if (m_activeScreenIndex == index) return;
    m_activeScreenIndex = index;
    emit activeScreenChanged();
}

int DisplayManager::screenCount() const {
    return QGuiApplication::screens().size();
}

void DisplayManager::refresh() {
    const int count = QGuiApplication::screens().size();
    const int nextIndex = count > 0 ? qBound(0, m_activeScreenIndex, count - 1) : 0;
    const bool selectionChanged = nextIndex != m_activeScreenIndex;
    m_activeScreenIndex = nextIndex;
    emit screensChanged();
    if (selectionChanged) emit activeScreenChanged();
}
