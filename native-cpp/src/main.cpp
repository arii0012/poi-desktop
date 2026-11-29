#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QQuickStyle>
#include <QPalette>
#include <QStyleFactory>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QMutex>
#include <QMutexLocker>
#include <QStandardPaths>
#include <QTextStream>
#include <QQmlError>
#include <QIcon>
#include <cstdlib>
#include "WindowController.h"
#include "AppSettings.h"
#include "DisplayManager.h"
#include "SystemIntegration.h"
#include "SystemMonitor.h"
#include "NowPlaying.h"
#include "VideoCapture.h"
#include "WallpaperManager.h"
#include "AudioReactive.h"
#include "FeatureFlags.h"
#include "ProductivityManager.h"
#include "NotificationManager.h"
#include "UpdateChecker.h"
#include "ShaderCompiler.h"

namespace {
QFile g_logFile;
QMutex g_logMutex;
QtMessageHandler g_defaultMessageHandler = nullptr;

void writeLog(QtMsgType type, const QMessageLogContext &context, const QString &message) {
    QMutexLocker locker(&g_logMutex);
    if (!g_logFile.isOpen()) {
        if (g_defaultMessageHandler)
            g_defaultMessageHandler(type, context, message);
        return;
    }

    const char *level = "INFO";
    switch (type) {
    case QtDebugMsg: level = "DEBUG"; break;
    case QtInfoMsg: level = "INFO"; break;
    case QtWarningMsg: level = "WARNING"; break;
    case QtCriticalMsg: level = "CRITICAL"; break;
    case QtFatalMsg: level = "FATAL"; break;
    }
    QTextStream stream(&g_logFile);
    stream << QDateTime::currentDateTime().toString(Qt::ISODateWithMs)
           << " [" << level << "] " << message << Qt::endl;
    stream.flush();
    if (g_defaultMessageHandler)
        g_defaultMessageHandler(type, context, message);
}
}

int main(int argc, char *argv[]) {
    // Use Qt Quick's portable QML style rather than the host OS widget style.
    // All visible controls are then painted by poidester's own QML components.
    QQuickStyle::setStyle(QStringLiteral("Basic"));
    QApplication app(argc, argv);
    app.setStyle(QStyleFactory::create(QStringLiteral("Fusion")));
    QPalette dialogPalette;
    dialogPalette.setColor(QPalette::Window, QColor(QStringLiteral("#111b2d")));
    dialogPalette.setColor(QPalette::WindowText, QColor(QStringLiteral("#eaf1ff")));
    dialogPalette.setColor(QPalette::Base, QColor(QStringLiteral("#0c1627")));
    dialogPalette.setColor(QPalette::AlternateBase, QColor(QStringLiteral("#17243a")));
    dialogPalette.setColor(QPalette::Text, QColor(QStringLiteral("#eaf1ff")));
    dialogPalette.setColor(QPalette::Button, QColor(QStringLiteral("#22334c")));
    dialogPalette.setColor(QPalette::ButtonText, QColor(QStringLiteral("#eaf1ff")));
    dialogPalette.setColor(QPalette::Highlight, QColor(QStringLiteral("#6e9fff")));
    dialogPalette.setColor(QPalette::HighlightedText, QColor(QStringLiteral("#ffffff")));
    dialogPalette.setColor(QPalette::Disabled, QPalette::Text, QColor(QStringLiteral("#718098")));
    dialogPalette.setColor(QPalette::Disabled, QPalette::ButtonText, QColor(QStringLiteral("#718098")));
    app.setPalette(dialogPalette);
    QApplication::setQuitOnLastWindowClosed(false);
    QGuiApplication::setApplicationName("poidester");
    QGuiApplication::setOrganizationName("Poidester");
    QGuiApplication::setApplicationVersion("2.0.0");
    QGuiApplication::setWindowIcon(QIcon(QStringLiteral(":/assets/poidester-avatar.svg")));

    const QString logDirectory =
        QStandardPaths::writableLocation(QStandardPaths::AppLocalDataLocation) + QStringLiteral("/logs");
    QDir().mkpath(logDirectory);
    const QString logPath = logDirectory + QStringLiteral("/Poidester.log");
    if (QFileInfo::exists(logPath) && QFileInfo(logPath).size() > 2 * 1024 * 1024) {
        QFile::remove(logPath + QStringLiteral(".1"));
        QFile::rename(logPath, logPath + QStringLiteral(".1"));
    }
    g_logFile.setFileName(logPath);
    g_logFile.open(QIODevice::WriteOnly | QIODevice::Append | QIODevice::Text);
    g_defaultMessageHandler = qInstallMessageHandler(writeLog);
    qInfo().noquote() << "poidester starting; log file:" << logPath;

    WindowController windowController;
    AppSettings settings;
    DisplayManager displayManager;
    SystemIntegration systemIntegration;
    SystemMonitor systemMonitor;
    NowPlaying nowPlaying;
    VideoCapture videoCapture;
    ShaderCompiler shaderCompiler;
    QQmlApplicationEngine engine;
    WallpaperManager wallpaperManager(&displayManager, &engine);
    AudioReactive audioReactive;
    FeatureFlags featureFlags;
    ProductivityManager productivityManager;
    NotificationManager notificationManager;
    UpdateChecker updateChecker;
    auto updateAutoPause = [&featureFlags, &systemMonitor, &wallpaperManager]() {
        const bool pause =
            (featureFlags.isEnabled(QStringLiteral("fullscreen-pause")) && systemMonitor.fullscreenAppActive()) ||
            (featureFlags.isEnabled(QStringLiteral("auto-pause")) && systemMonitor.idleSeconds() >= 600);
        wallpaperManager.setPaused(pause);
    };
    QObject::connect(&systemMonitor, &SystemMonitor::fullscreenAppActiveChanged, &app, updateAutoPause);
    QObject::connect(&systemMonitor, &SystemMonitor::idleSecondsChanged, &app, updateAutoPause);
    QObject::connect(&featureFlags, &FeatureFlags::featureToggled, &audioReactive,
                     [&audioReactive, &wallpaperManager, &updateAutoPause](const QString &name, bool enabled) {
        if ((name == QStringLiteral("audio-reactive") ||
             name == QStringLiteral("audio-loopback")) && !enabled)
            audioReactive.stop();
        if (name == QStringLiteral("live-wallpaper") && !enabled)
            wallpaperManager.stopAll();
        if (name == QStringLiteral("auto-pause") ||
            name == QStringLiteral("fullscreen-pause"))
            updateAutoPause();
    });
    updateAutoPause();
    engine.rootContext()->setContextProperty("windowController", &windowController);
    engine.rootContext()->setContextProperty("appSettings", &settings);
    engine.rootContext()->setContextProperty("displayManager", &displayManager);
    engine.rootContext()->setContextProperty("systemIntegration", &systemIntegration);
    engine.rootContext()->setContextProperty("systemMonitor", &systemMonitor);
    engine.rootContext()->setContextProperty("nowPlaying", &nowPlaying);
    engine.rootContext()->setContextProperty("videoCapture", &videoCapture);
    engine.rootContext()->setContextProperty("shaderCompiler", &shaderCompiler);
    engine.rootContext()->setContextProperty("wallpaperManager", &wallpaperManager);
    engine.rootContext()->setContextProperty("audioReactive", &audioReactive);
    engine.rootContext()->setContextProperty("featureFlags", &featureFlags);
    engine.rootContext()->setContextProperty("productivityManager", &productivityManager);
    engine.rootContext()->setContextProperty("notificationManager", &notificationManager);
    engine.rootContext()->setContextProperty("updateChecker", &updateChecker);
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app,
                     [&app](const QUrl &url) {
        qCritical().noquote() << "QML root creation failed:" << url;
        app.exit(EXIT_FAILURE);
    }, Qt::QueuedConnection);
    QObject::connect(&engine, &QQmlApplicationEngine::warnings, &app,
                     [](const QList<QQmlError> &warnings) {
        for (const auto &warning : warnings)
            qCritical().noquote() << "QML:" << warning.toString();
    });
    engine.loadFromModule("Poidester", "Main");
    if (engine.rootObjects().isEmpty()) {
        qCritical() << "QML engine loaded Poidester/Main but created no root objects.";
        qCritical() << "Check the QML warnings above and the application log for missing imports or component errors.";
        return EXIT_FAILURE;
    }

    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
    if (!window) {
        qCritical() << "QML root object is not a QQuickWindow.";
        return EXIT_FAILURE;
    }
    windowController.setWindow(window);
    systemIntegration.setMainWindow(window);
    window->show();
    window->raise();
    window->requestActivate();
    qInfo() << "poidester startup complete; main window visible:" << window->isVisible();
    return app.exec();
}
