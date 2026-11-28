#include "WallpaperManager.h"
#include "DisplayManager.h"

#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickWindow>
#include <QScreen>
#include <QGuiApplication>
#include <QUrl>

#ifdef Q_OS_WIN
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>

namespace {
HWND findDesktopWorkerWindow() {
    HWND progman = FindWindowW(L"Progman", nullptr);
    if (progman) {
        DWORD_PTR result = 0;
        SendMessageTimeoutW(progman, 0x052C, 0, 0, SMTO_NORMAL, 1000, &result);
    }

    struct SearchData { HWND worker = nullptr; };
    SearchData data;
    EnumWindows([](HWND top, LPARAM parameter) -> BOOL {
        auto *search = reinterpret_cast<SearchData *>(parameter);
        HWND view = FindWindowExW(top, nullptr, L"SHELLDLL_DefView", nullptr);
        if (!view)
            return TRUE;
        search->worker = FindWindowExW(nullptr, top, L"WorkerW", nullptr);
        return FALSE;
    }, reinterpret_cast<LPARAM>(&data));

    return data.worker ? data.worker : progman;
}
}
#endif

WallpaperManager::WallpaperManager(DisplayManager *displays, QQmlEngine *engine, QObject *parent)
    : QObject(parent), m_displays(displays), m_engine(engine) {}

WallpaperManager::~WallpaperManager() {
    stopAll();
}

bool WallpaperManager::running() const {
    return activeWallpaperCount() > 0;
}

bool WallpaperManager::paused() const { return m_paused; }

int WallpaperManager::activeWallpaperCount() const {
    int count = 0;
    for (const auto &window : m_windows)
        if (window)
            ++count;
    return count;
}

bool WallpaperManager::startSelected() {
#ifdef Q_OS_WIN
    const auto screens = QGuiApplication::screens();
    const int index = m_displays ? m_displays->activeScreenIndex() : 0;
    if (index < 0 || index >= screens.size()) {
        emit operationFailed(tr("The selected display is no longer available."));
        return false;
    }
    return startOnScreen(screens.at(index));
#else
    emit operationFailed(tr("Live desktop wallpaper hosting is currently supported on Windows only."));
    return false;
#endif
}

bool WallpaperManager::startAll() {
#ifdef Q_OS_WIN
    bool success = true;
    const auto screens = QGuiApplication::screens();
    for (QScreen *screen : screens)
        success = startOnScreen(screen) && success;
    return success;
#else
    emit operationFailed(tr("Live desktop wallpaper hosting is currently supported on Windows only."));
    return false;
#endif
}

bool WallpaperManager::startOnScreen(QScreen *screen) {
#ifdef Q_OS_WIN
    if (!screen || !m_engine)
        return false;

    for (const auto &existing : m_windows) {
        if (existing && existing->screen() == screen)
            return true;
    }

    QQmlComponent component(m_engine, QUrl(QStringLiteral("qrc:/qt/qml/CodeWall/qml/WallpaperView.qml")));
    if (component.isError()) {
        emit operationFailed(component.errorString());
        return false;
    }

    QObject *object = component.create();
    auto *window = qobject_cast<QQuickWindow *>(object);
    if (!window) {
        delete object;
        emit operationFailed(tr("Could not create the wallpaper scene."));
        return false;
    }

    window->setScreen(screen);
    window->setProperty("paused", m_paused);
    window->setFlags(Qt::FramelessWindowHint | Qt::Tool);
    window->setGeometry(screen->geometry());
    // Keep the native window hidden until it has been parented and positioned.
    // This avoids briefly flashing an ordinary top-level window over the desktop.

    HWND worker = findDesktopWorkerWindow();
    HWND hwnd = reinterpret_cast<HWND>(window->winId());
    if (!worker || !hwnd) {
        window->close();
        window->deleteLater();
        emit operationFailed(tr("Windows desktop host window could not be located."));
        return false;
    }

    // SetParent returns the previous parent, which may legitimately be NULL.
    // Clear last-error first so that a NULL return can be distinguished from failure.
    SetLastError(ERROR_SUCCESS);
    const HWND previousParent = SetParent(hwnd, worker);
    const DWORD parentError = GetLastError();
    if (!previousParent && parentError != ERROR_SUCCESS) {
        window->close();
        window->deleteLater();
        emit operationFailed(
            tr("Windows could not attach the wallpaper to the desktop (error %1).")
                .arg(static_cast<qulonglong>(parentError)));
        return false;
    }

    SetLastError(ERROR_SUCCESS);
    const LONG_PTR style = GetWindowLongPtrW(hwnd, GWL_STYLE);
    const DWORD getStyleError = GetLastError();
    if (style == 0 && getStyleError != ERROR_SUCCESS) {
        SetParent(hwnd, previousParent);
        window->close();
        window->deleteLater();
        emit operationFailed(
            tr("Windows could not read the wallpaper window style (error %1).")
                .arg(static_cast<qulonglong>(getStyleError)));
        return false;
    }

    SetLastError(ERROR_SUCCESS);
    const LONG_PTR previousStyle =
        SetWindowLongPtrW(hwnd, GWL_STYLE, (style & ~WS_POPUP) | WS_CHILD);
    const DWORD styleError = GetLastError();
    if (previousStyle == 0 && styleError != ERROR_SUCCESS) {
        SetParent(hwnd, previousParent);
        window->close();
        window->deleteLater();
        emit operationFailed(
            tr("Windows could not configure the wallpaper window (error %1).")
                .arg(static_cast<qulonglong>(styleError)));
        return false;
    }

    const QRect geometry = screen->geometry();
    if (!SetWindowPos(hwnd, HWND_BOTTOM, geometry.x(), geometry.y(),
                      geometry.width(), geometry.height(),
                      SWP_NOACTIVATE | SWP_FRAMECHANGED)) {
        const DWORD positionError = GetLastError();
        SetWindowLongPtrW(hwnd, GWL_STYLE, previousStyle);
        SetParent(hwnd, previousParent);
        window->close();
        window->deleteLater();
        emit operationFailed(
            tr("Windows could not position the wallpaper window (error %1).")
                .arg(static_cast<qulonglong>(positionError)));
        return false;
    }

    // Show only after the HWND is a correctly positioned desktop child.
    // QWindow::show() does not request activation for this tool window.
    window->show();

    m_windows.append(QPointer<QQuickWindow>(window));
    connect(window, &QObject::destroyed, this, [this]() { emit runningChanged(); });
    emit runningChanged();
    return true;
#else
    Q_UNUSED(screen);
    return false;
#endif
}

void WallpaperManager::stopWindow(QQuickWindow *window) {
    if (!window)
        return;
#ifdef Q_OS_WIN
    HWND hwnd = reinterpret_cast<HWND>(window->winId());
    if (hwnd) {
        SetParent(hwnd, nullptr);
        const LONG_PTR style = GetWindowLongPtrW(hwnd, GWL_STYLE);
        SetWindowLongPtrW(hwnd, GWL_STYLE, (style & ~WS_CHILD) | WS_POPUP);
    }
#endif
    window->close();
    window->deleteLater();
}

void WallpaperManager::setPaused(bool paused) {
    if (m_paused == paused) return;
    m_paused = paused;
    for (const auto &window : m_windows)
        if (window) window->setProperty("paused", m_paused);
    emit pausedChanged();
}

void WallpaperManager::stopAll() {
    const auto windows = m_windows;
    m_windows.clear();
    for (const auto &window : windows)
        stopWindow(window);
    emit runningChanged();
}
