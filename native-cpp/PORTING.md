# Native rewrite checklist

The original Electron implementation is retained as a behavioral reference. Port each subsystem into C++/Qt and verify parity before considering it complete.

| Existing capability | Native target | Status |
|---|---|---|
| Frameless window and window controls | QQuickWindow + Win32 integration | Foundation |
| Main navigation / rounded panels / themes | Qt Quick Controls + QML | Foundation |
| 3D PBR sphere preview | Qt Quick 3D | Foundation |
| Planet / ocean / black-hole / particles / tunnel scenes | Qt Quick 3D + custom materials | Pending |
| 12 built-in presets and user presets | C++ preset repository + JSON | Pending |
| Color Studio and lighting controls | C++ view model + QML | Pending |
| Weather, aurora, rain, snow, fog, rays | Native particle/material systems | Pending |
| Audio-reactive rendering / Now Playing | Windows Core Audio + media session APIs | Pending |
| Multi-monitor live wallpaper / WorkerW | Win32 native wallpaper host | Pending |
| Auto-pause games, idle and battery behavior | Win32 process/power notifications | Pending |
| Shader editor and texture/HDR import | Qt editor + Qt image pipeline | Pending |
| WebM/timelapse export | Native frame capture + encoder integration | Pending |
| System tray, autostart, update checks, logs | Qt + Windows APIs | Pending |
| RU/EN localization | Qt Linguist | Pending |
| Installer and portable EXE | CMake packaging / WiX or NSIS | Pending |

## Acceptance gates
1. Clean Windows x64 configure and Release build.
2. Launch test: no blank/black window; titlebar buttons work.
3. Scene rendering and UI remain responsive together.
4. Feature-by-feature parity tests against the Electron reference.
5. Portable package and installer tested on a clean Windows environment.
6. Only after all gates pass, mark the native edition complete.
