#include "SystemMonitor.h"
#ifdef Q_OS_WIN
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <cstdlib>
#endif

SystemMonitor::SystemMonitor(QObject *parent) : QObject(parent) {
    connect(&m_timer, &QTimer::timeout, this, &SystemMonitor::poll);
    m_timer.setInterval(1000);
    poll();
    m_timer.start();
}
bool SystemMonitor::fullscreenAppActive() const { return m_fullscreenAppActive; }
bool SystemMonitor::onBattery() const { return m_onBattery; }
qulonglong SystemMonitor::idleSeconds() const { return m_idleSeconds; }

void SystemMonitor::poll() {
#ifdef Q_OS_WIN
    qulonglong idle = 0;
    LASTINPUTINFO lastInput{};
    lastInput.cbSize = sizeof(LASTINPUTINFO);
    if (GetLastInputInfo(&lastInput))
        idle = static_cast<qulonglong>(static_cast<DWORD>(GetTickCount() - lastInput.dwTime) / 1000U);

    bool battery = false;
    SYSTEM_POWER_STATUS power{};
    if (GetSystemPowerStatus(&power))
        battery = power.ACLineStatus == 0;

    bool fullscreen = false;
    const HWND foreground = GetForegroundWindow();
    if (foreground && IsWindowVisible(foreground) && !IsIconic(foreground)) {
        DWORD processId = 0;
        GetWindowThreadProcessId(foreground, &processId);
        if (processId != GetCurrentProcessId()) {
            RECT rect{};
            const HMONITOR monitor = MonitorFromWindow(foreground, MONITOR_DEFAULTTONEAREST);
            MONITORINFO monitorInfo{};
            monitorInfo.cbSize = sizeof(MONITORINFO);
            if (GetWindowRect(foreground, &rect) && monitor && GetMonitorInfoW(monitor, &monitorInfo)) {
                constexpr LONG tolerance = 2;
                fullscreen =
                    std::abs(rect.left - monitorInfo.rcMonitor.left) <= tolerance &&
                    std::abs(rect.top - monitorInfo.rcMonitor.top) <= tolerance &&
                    std::abs(rect.right - monitorInfo.rcMonitor.right) <= tolerance &&
                    std::abs(rect.bottom - monitorInfo.rcMonitor.bottom) <= tolerance;
            }
        }
    }

    if (m_idleSeconds != idle) { m_idleSeconds = idle; emit idleSecondsChanged(); }
    if (m_onBattery != battery) { m_onBattery = battery; emit onBatteryChanged(); }
    if (m_fullscreenAppActive != fullscreen) {
        m_fullscreenAppActive = fullscreen;
        emit fullscreenAppActiveChanged();
    }
#endif
}
