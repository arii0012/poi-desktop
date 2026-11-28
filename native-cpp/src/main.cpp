#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include "WindowController.h"
#include "AppSettings.h"
#include "DisplayManager.h"

int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName("CodeWall 3D");
    QGuiApplication::setOrganizationName("CodeWall");
    QGuiApplication::setApplicationVersion("2.0.0");

    WindowController windowController;
    AppSettings settings;
    DisplayManager displayManager;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("windowController", &windowController);
    engine.rootContext()->setContextProperty("appSettings", &settings);
    engine.rootContext()->setContextProperty("displayManager", &displayManager);
    engine.loadFromModule("CodeWall", "Main");
    if (engine.rootObjects().isEmpty()) return -1;

    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
    windowController.setWindow(window);
    return app.exec();
}
