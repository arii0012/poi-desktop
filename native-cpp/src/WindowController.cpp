#include "WindowController.h"
#include <QQuickWindow>
#include <QWindow>
WindowController::WindowController(QObject *parent) : QObject(parent) {}
void WindowController::setWindow(QQuickWindow *window) {
    m_window = window;
    if (window) {
        connect(window, &QWindow::windowStateChanged, this, &WindowController::maximizedChanged);
    }
}
bool WindowController::maximized() const { return m_window && (m_window->windowState() & Qt::WindowMaximized); }
void WindowController::minimize() { if (m_window) m_window->showMinimized(); }
void WindowController::toggleMaximize() {
    if (!m_window) return;
    (m_window->windowState() & Qt::WindowMaximized) ? m_window->showNormal() : m_window->showMaximized();
    emit maximizedChanged();
}
void WindowController::close() { if (m_window) m_window->close(); }
void WindowController::startSystemMove() { if (m_window) m_window->startSystemMove(); }
