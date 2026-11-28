#include "SystemIntegration.h"

#include <QApplication>
#include <QAction>
#include <QCoreApplication>
#include <QDir>
#include <QIcon>
#include <QQuickWindow>
#include <QSettings>
#include <QStyle>
#include <QDesktopServices>
#include <QHash>
#include <QUrl>
#include <QDir>
#include <QDirIterator>
#include <QFileInfo>
#include <QStandardPaths>
#include <QVariantMap>
#include <QSet>
#include <algorithm>

namespace {
QString startupRegistryPath() {
    return QStringLiteral("HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Run");
}
QString startupValueName() {
    return QStringLiteral("CodeWall3D");
}
QString desktopShortcutPathFor(const QString &sourcePath) {
    const QString desktop = QStandardPaths::writableLocation(QStandardPaths::DesktopLocation);
    return QDir(desktop).filePath(QStringLiteral("CodeWall - ") + QFileInfo(sourcePath).fileName());
}
}

SystemIntegration::SystemIntegration(QObject *parent)
    : QObject(parent), m_tray(QIcon()) {
    auto *showAction = m_trayMenu.addAction(tr("Open CodeWall 3D"));
    connect(showAction, &QAction::triggered, this, &SystemIntegration::showMainWindow);

    m_trayMenu.addSeparator();
    auto *quitAction = m_trayMenu.addAction(tr("Exit"));
    connect(quitAction, &QAction::triggered, this, &SystemIntegration::quitApplication);

    m_tray.setContextMenu(&m_trayMenu);
    m_tray.setToolTip(QStringLiteral("CodeWall 3D"));
    m_tray.setIcon(QApplication::style()->standardIcon(QStyle::SP_ComputerIcon));
    connect(&m_tray, &QSystemTrayIcon::activated, this,
            [this](QSystemTrayIcon::ActivationReason reason) {
        if (reason == QSystemTrayIcon::Trigger || reason == QSystemTrayIcon::DoubleClick)
            showMainWindow();
    });
    connect(&m_trayCheckTimer, &QTimer::timeout,
            this, &SystemIntegration::updateTrayAvailability);
    m_trayCheckTimer.setInterval(2000);
    m_trayCheckTimer.start();
    updateTrayAvailability();
}

bool SystemIntegration::trayAvailable() const {
    return m_trayAvailable;
}

bool SystemIntegration::autoStartEnabled() const {
#ifdef Q_OS_WIN
    QSettings startup(startupRegistryPath(), QSettings::NativeFormat);
    return startup.contains(startupValueName());
#else
    return false;
#endif
}

QString SystemIntegration::autoStartError() const {
    return m_autoStartError;
}

void SystemIntegration::setAutoStartError(const QString &message) {
    if (m_autoStartError == message)
        return;
    m_autoStartError = message;
    emit autoStartErrorChanged();
}

void SystemIntegration::setMainWindow(QQuickWindow *window) {
    m_window = window;
    if (m_window && m_trayAvailable)
        m_tray.show();
}

void SystemIntegration::setAutoStartEnabled(bool enabled) {
#ifdef Q_OS_WIN
    QSettings startup(startupRegistryPath(), QSettings::NativeFormat);
    if (enabled) {
        const QString executable = QDir::toNativeSeparators(QCoreApplication::applicationFilePath());
        startup.setValue(startupValueName(), QStringLiteral("\"%1\"").arg(executable));
    } else {
        startup.remove(startupValueName());
    }
    startup.sync();
    if (startup.status() != QSettings::NoError || startup.contains(startupValueName()) != enabled) {
        setAutoStartError(tr("Could not update the Windows startup setting. Check registry permissions and try again."));
        emit autoStartChanged();
        return;
    }
    setAutoStartError({});
    emit autoStartChanged();
#else
    Q_UNUSED(enabled);
#endif
}

void SystemIntegration::showMainWindow() {
    if (!m_window)
        return;
    m_window->show();
    m_window->raise();
    m_window->requestActivate();
}

void SystemIntegration::quitApplication() {
    m_tray.hide();
    QCoreApplication::quit();
}

void SystemIntegration::updateTrayAvailability() {
    const bool available = QSystemTrayIcon::isSystemTrayAvailable();
    if (m_trayAvailable == available)
        return;
    m_trayAvailable = available;
    if (m_trayAvailable && m_window)
        m_tray.show();
    else
        m_tray.hide();
    emit trayAvailableChanged();
}

QVariantList SystemIntegration::allDesktopApplications() const {
    QVariantList result;
#ifdef Q_OS_WIN
    QSet<QString> seen;
    QSettings hiddenSettings;
    const QStringList hidden = hiddenSettings.value(QStringLiteral("desktopIcons/hidden")).toStringList();
    const QStringList created = hiddenSettings.value(QStringLiteral("desktopIcons/created")).toStringList();
    const QStringList roots = QStandardPaths::standardLocations(QStandardPaths::ApplicationsLocation);
    for (const QString &rootPath : roots) {
        const QString root = QDir(rootPath).canonicalPath();
        if (root.isEmpty()) continue;
        QDirIterator it(root, QStringList{"*.lnk", "*.url"}, QDir::Files, QDirIterator::Subdirectories);
        while (it.hasNext() && result.size() < 300) {
            const QString path = QFileInfo(it.next()).canonicalFilePath();
            if (path.isEmpty() || seen.contains(path)) continue;
            const QString normalizedRoot = QDir::cleanPath(root) + QDir::separator();
            if (!QDir::cleanPath(path).startsWith(normalizedRoot, Qt::CaseInsensitive)) continue;
            const QString name = QFileInfo(path).completeBaseName().trimmed();
            if (name.isEmpty() || name.startsWith('.') ||
                name.contains(QStringLiteral("uninstall"), Qt::CaseInsensitive) ||
                name.contains(QStringLiteral("readme"), Qt::CaseInsensitive)) continue;
            seen.insert(path);
            QVariantMap app;
            app.insert(QStringLiteral("name"), name);
            app.insert(QStringLiteral("path"), path);
            app.insert(QStringLiteral("visible"), !hidden.contains(path));
            const QString desktopPath = desktopShortcutPathFor(path);
            app.insert(QStringLiteral("desktopShortcut"), desktopPath);
            app.insert(QStringLiteral("onDesktop"), created.contains(path) && QFileInfo::exists(desktopPath));
            result.append(app);
        }
    }
    std::sort(result.begin(), result.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(QStringLiteral("name")).toString().compare(
            b.toMap().value(QStringLiteral("name")).toString(), Qt::CaseInsensitive) < 0;
    });
#endif
    return result;
}
QVariantList SystemIntegration::desktopApplications() const {
    QVariantList result;
    for (const QVariant &entry : allDesktopApplications()) {
        const QVariantMap app = entry.toMap();
        if (app.value(QStringLiteral("visible")).toBool()) result.append(app);
    }
    return result;
}
bool SystemIntegration::launchDesktopApplication(const QString &shortcutPath) {
#ifdef Q_OS_WIN
    const QFileInfo target(shortcutPath);
    const QString path = target.canonicalFilePath();
    if (path.isEmpty() || !target.isFile() ||
        (target.suffix().compare(QStringLiteral("lnk"), Qt::CaseInsensitive) != 0 &&
         target.suffix().compare(QStringLiteral("url"), Qt::CaseInsensitive) != 0)) return false;
    bool allowed = false;
    for (const QString &rootPath : QStandardPaths::standardLocations(QStandardPaths::ApplicationsLocation)) {
        const QString root = QDir(rootPath).canonicalPath();
        if (!root.isEmpty() && QDir::cleanPath(path).startsWith(QDir::cleanPath(root) + QDir::separator(), Qt::CaseInsensitive)) {
            allowed = true;
            break;
        }
    }
    if (!allowed) return false;
    return QDesktopServices::openUrl(QUrl::fromLocalFile(path));
#else
    Q_UNUSED(shortcutPath);
    return false;
#endif
}
void SystemIntegration::setDesktopApplicationVisible(const QString &shortcutPath, bool visible) {
#ifdef Q_OS_WIN
    bool known = false;
    for (const QVariant &entry : allDesktopApplications()) {
        if (entry.toMap().value(QStringLiteral("path")).toString() == shortcutPath) {
            known = true;
            break;
        }
    }
    if (!known) return;
    QSettings settings;
    QStringList hidden = settings.value(QStringLiteral("desktopIcons/hidden")).toStringList();
    if (visible) hidden.removeAll(shortcutPath);
    else if (!hidden.contains(shortcutPath)) hidden.append(shortcutPath);
    settings.setValue(QStringLiteral("desktopIcons/hidden"), hidden);
    emit desktopApplicationsChanged();
#else
    Q_UNUSED(shortcutPath);
    Q_UNUSED(visible);
#endif
}

bool SystemIntegration::addDesktopShortcut(const QString &shortcutPath) {
#ifdef Q_OS_WIN
    bool known = false;
    for (const QVariant &entry : allDesktopApplications()) {
        if (entry.toMap().value(QStringLiteral("path")).toString() == shortcutPath) {
            known = true;
            break;
        }
    }
    if (!known) return false;
    const QString desktopDirectory = QStandardPaths::writableLocation(QStandardPaths::DesktopLocation);
    if (desktopDirectory.isEmpty()) return false;
    QSettings settings;
    QStringList created = settings.value(QStringLiteral("desktopIcons/created")).toStringList();
    const QString target = desktopShortcutPathFor(shortcutPath);
    if (created.contains(shortcutPath) && QFileInfo::exists(target)) return true;
    if (QFileInfo::exists(target)) return false;
    if (!QDir().mkpath(QFileInfo(target).absolutePath()) || !QFile::copy(shortcutPath, target)) return false;
    created.append(shortcutPath);
    settings.setValue(QStringLiteral("desktopIcons/created"), created);
    emit desktopApplicationsChanged();
    return true;
#else
    Q_UNUSED(shortcutPath);
    return false;
#endif
}
bool SystemIntegration::removeDesktopShortcut(const QString &shortcutPath) {
#ifdef Q_OS_WIN
    QSettings settings;
    QStringList created = settings.value(QStringLiteral("desktopIcons/created")).toStringList();
    if (!created.contains(shortcutPath)) return false;
    const QString target = desktopShortcutPathFor(shortcutPath);
    if (QFileInfo::exists(target) && !QFile::remove(target)) return false;
    created.removeAll(shortcutPath);
    settings.setValue(QStringLiteral("desktopIcons/created"), created);
    emit desktopApplicationsChanged();
    return true;
#else
    Q_UNUSED(shortcutPath);
    return false;
#endif
}

void SystemIntegration::openWindowsSettings(const QString &page) {
#ifdef Q_OS_WIN
    const QString key = page.trimmed().toLower();
    const QHash<QString, QString> pages{
        {QStringLiteral("wifi"), QStringLiteral("ms-settings:network-wifi")},
        {QStringLiteral("bluetooth"), QStringLiteral("ms-settings:bluetooth")},
        {QStringLiteral("sound"), QStringLiteral("ms-settings:sound")},
        {QStringLiteral("display"), QStringLiteral("ms-settings:display")},
        {QStringLiteral("notifications"), QStringLiteral("ms-settings:notifications")},
        {QStringLiteral("focus"), QStringLiteral("ms-settings:quiethours")}
    };
    const QString target = pages.value(key);
    if (!target.isEmpty()) QDesktopServices::openUrl(QUrl(target));
#else
    Q_UNUSED(page);
#endif
}
