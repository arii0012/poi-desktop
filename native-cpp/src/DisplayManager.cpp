#include "DisplayManager.h"

#include <QGuiApplication>
#include <QScreen>
#include <QRect>

DisplayManager::DisplayManager(QObject *parent) : QObject(parent) {
    QGuiApplication *application = qGuiApp;
    const auto watchScreen = [this](QScreen *screen) {
        if (!screen) return;
        connect(screen, &QScreen::geometryChanged, this, [this](const QRect &) { refresh(); });
        connect(screen, &QScreen::logicalDotsPerInchChanged, this, [this](qreal) { refresh(); });
    };
    for (QScreen *screen : application->screens()) watchScreen(screen);
    connect(application, &QGuiApplication::screenAdded, this, [this, watchScreen](QScreen *screen) {
        watchScreen(screen);
        refresh();
    });
    connect(application, &QGuiApplication::screenRemoved, this, [this](QScreen *) { refresh(); });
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
        item.insert("geometry", QStringLiteral("%1, %2  •  %3 × %4").arg(geometry.x()).arg(geometry.y()).arg(geometry.width()).arg(geometry.height()));
        item.insert("primary", screen == primary);
        item.insert("devicePixelRatio", screen->devicePixelRatio());
        result.append(item);
    }
    return result;
}

int DisplayManager::activeScreenIndex() const {
    const auto availableScreens = QGuiApplication::screens();
    if (!m_activeScreen) return 0;
    for (qsizetype index = 0; index < availableScreens.size(); ++index)
        if (availableScreens.at(index) == m_activeScreen) return static_cast<int>(index);
    return 0;
}

void DisplayManager::setActiveScreenIndex(int index) {
    const auto availableScreens = QGuiApplication::screens();
    QScreen *nextScreen = nullptr;
    if (!availableScreens.isEmpty()) {
        index = qBound(0, index, static_cast<int>(availableScreens.size()) - 1);
        nextScreen = availableScreens.at(index);
    }
    if (m_activeScreen == nextScreen) return;
    m_activeScreen = nextScreen;
    emit activeScreenChanged();
}

int DisplayManager::screenCount() const { return QGuiApplication::screens().size(); }

void DisplayManager::refresh() {
    const auto availableScreens = QGuiApplication::screens();
    QScreen *nextScreen = nullptr;
    if (!availableScreens.isEmpty()) {
        if (m_activeScreen && availableScreens.contains(m_activeScreen.data()))
            nextScreen = m_activeScreen.data();
        else {
            QScreen *primary = QGuiApplication::primaryScreen();
            nextScreen = primary && availableScreens.contains(primary) ? primary : availableScreens.first();
        }
    }
    const bool selectionChanged = m_activeScreen != nextScreen;
    m_activeScreen = nextScreen;
    emit screensChanged();
    if (selectionChanged) emit activeScreenChanged();
}
