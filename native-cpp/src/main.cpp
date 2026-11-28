#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include "WindowController.h"
#include "AppSettings.h"
#include "DisplayManager.h"
#include "SystemIntegration.h"
#include "WallpaperManager.h"
#include "AudioReactive.h"
#include "FeatureFlags.h"

int main(int argc, char *argv[]) {
    QApplication app(argc, argv);
    QApplication::setQuitOnLastWindowClosed(false);
    QGuiApplication::setApplicationName("CodeWall 3D");
    QGuiApplication::setOrganizationName("CodeWall");
    QGuiApplication::setApplicationVersion("2.0.0");

    WindowController windowController;
    AppSettings settings;
    DisplayManager displayManager;
    SystemIntegration systemIntegration;
    QQmlApplicationEngine engine;
    WallpaperManager wallpaperManager(&displayManager, &engine);
    AudioReactive audioReactive;
    FeatureFlags featureFlags;
    QObject::connect(&featureFlags, &FeatureFlags::featureToggled, &audioReactive,
                     [&audioReactive, &wallpaperManager](const QString &name, bool enabled) {
        if ((name == QStringLiteral("audio-reactive") ||
             name == QStringLiteral("audio-loopback")) && !enabled)
            audioReactive.stop();
        if (name == QStringLiteral("live-wallpaper") && !enabled)
            wallpaperManager.stopAll();
    });
    engine.rootContext()->setContextProperty("windowController", &windowController);
    engine.rootContext()->setContextProperty("appSettings", &settings);
    engine.rootContext()->setContextProperty("displayManager", &displayManager);
    engine.rootContext()->setContextProperty("systemIntegration", &systemIntegration);
    engine.rootContext()->setContextProperty("wallpaperManager", &wallpaperManager);
    engine.rootContext()->setContextProperty("audioReactive", &audioReactive);
    engine.rootContext()->setContextProperty("featureFlags", &featureFlags);
    engine.loadFromModule("CodeWall", "Main");
    if (engine.rootObjects().isEmpty()) return -1;

    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
    windowController.setWindow(window);
    systemIntegration.setMainWindow(window);
    return app.exec();
}
