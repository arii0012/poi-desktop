# Native rewrite checklist

The original Electron implementation is retained as a behavioral reference. Port each subsystem into C++/Qt and verify parity before considering it complete.

| Existing capability | Native target | Status |
|---|---|---|
| Frameless rounded window and window controls | QQuickWindow + Qt Quick | Implemented (CI build passed) |
| Main navigation / rounded panels / five themes | Qt Quick Controls + QML | Partial: shell and theme switching implemented |
| 3D PBR sphere preview and basic scene modes | Qt Quick 3D | Partial: sphere, ocean-style surface, planet color, black-hole and particle previews |
| Planet / ocean / black-hole / particles / tunnel scenes | Qt Quick 3D + custom materials | Partial: basic scene variants exist; detailed tunnel and material work pending |
| 12 built-in presets and user presets | C++ preset repository + JSON | Partial: custom presets save/load/delete scene, theme, color and material settings in JSON; full visual preset parity pending |
| Color Studio and lighting controls | C++ view model + QML | Partial: persisted base-color palette plus live metalness/roughness sliders; full HSV/light-direction editor pending |
| Weather, aurora, rain, snow, fog, rays | Native particle/material systems | Partial: animated rain/snow overlays and fog/aurora atmosphere toggles are wired and persisted; volumetric effects and sun rays pending |
| Audio-reactive rendering | Qt Multimedia audio input + radix-2 FFT | Partial: bass/mid/high bands from the default Windows input device drive the 3D sphere; system playback requires Stereo Mix or another loopback input |\n| Now Playing metadata | Windows media session APIs | Pending |
| Multi-monitor detection and target selection | QGuiApplication + QScreen + QML | Partial: enumerates connected displays, primary status, resolution and geometry; live wallpaper hosting / WorkerW pending |
| Multi-monitor live wallpaper / WorkerW | Win32 WorkerW host + per-display Qt Quick 3D windows | Partial: start selected/all displays and stop all; Windows desktop parenting is implemented but needs interactive testing on real Windows desktop configurations |
| Auto-pause games, idle and battery behavior | Win32 process/power notifications | Pending |
| Shader editor | Qt Quick 3D custom materials / shader tools | Pending |\n| Scene texture import | QFileDialog + Qt Quick 3D Texture | Partial: PNG/JPEG/BMP/WebP texture can be imported, persisted and applied to the primary material; HDR environment import pending |
| WebM/timelapse export | Native frame capture + encoder integration | Pending |
| System tray and Windows autostart | QSystemTrayIcon + Windows Run registry key | Partial: tray menu can show the app or exit; closing hides to tray; autostart toggle persists in the current-user Run key |
| Update checks and logs | Qt + Windows APIs | Pending |
| RU/EN localization | Qt Linguist | Partial: persisted language selector and translated primary navigation/page headings; full application-wide translation catalog pending |
| Portable ZIP and per-user Windows installer | windeployqt + NSIS | Partial: CI packages both outputs; installer install/uninstall flow awaits a successful full workflow run and clean-machine smoke test |

## Acceptance gates
1. Clean Windows x64 configure and Release build.
2. Launch test: no blank/black window; titlebar buttons work.
3. Scene rendering and UI remain responsive together.
4. Feature-by-feature parity tests against the Electron reference.
5. Portable package and installer tested on a clean Windows environment.
6. Only after all gates pass, mark the native edition complete.
