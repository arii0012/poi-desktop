# Native rewrite checklist

The original Electron implementation remains available as a behavioral reference. The native edition is developed separately in this directory.

| Existing capability | Native target | Status |
|---|---|---|
| Frameless rounded window and window controls | QQuickWindow + Qt Quick | Implemented in source; CI/runtime acceptance still required |
| Main navigation, rounded panels and interface themes | Qt Quick Controls + QML | Partial: eleven coordinated themes including Liquid Glass and Black Aura; the two signature themes apply coordinated surface, corner-radius, density and navigation presets; Glass/Dock/Pill/Gooey navigation is selectable; requested additional branded and seasonal palettes remain to be added |
| Wallpaper gallery | Qt Quick QML | Partial: searchable scene cards, category tabs, flip-to-description interaction and apply confirmation; the catalogue currently covers the seven built-in native scenes |
| Ambient background library | Qt Quick Canvas + QML | Partial: independently persisted boids-style particles, beams, interactive grid, moving gradient, shooting stars, zigzag waves and cursor glow; shared by studio and live wallpaper; further shader-quality effects remain |
| Comet Dial / FPS gauge | Qt Quick Canvas | Partial: animated arc and current UI frame-rate readout; it is a monitor, not a performance control |
| PC desktop preview and app shortcuts | QML + QStandardPaths + Windows Shell | Partial: monitor-style desktop mock-up discovers Start Menu shortcut files, lets users hide/restore icons and launches on double-click; it is not a VM or replacement desktop |
| PBR preview and scene library | Qt Quick 3D | Partial: persistent scene selection shared by studio and live wallpaper; dedicated Ocean, Planet, Black Hole, Neuro Tunnel and Asteroids geometry is wired; runtime visual/performance testing remains |
| Interactive 3D model studio and asset library | Qt Quick 3D AssetUtils RuntimeLoader | Partial: orbit/zoom, bounds-based framing, auto-rotate delay/speed, floating, exposure, environment intensity, floor/contact shadows and persistent settings; nine bundled glTF furniture/decor assets, 50 selectable procedural models across electronics/furniture/decor/transport/characters/fantasy, plus user GLB/glTF import; imported-asset material editing is limited to source PBR values |
| Detailed planet/ocean/black-hole/neuro-tunnel scenes | Qt Quick 3D + custom materials | Partial: basic scene variants exist; detailed geometry and materials remain |
| Built-in and user presets | QML + JSON storage | Partial: user presets save/load/delete scene, theme, color and material settings; imported preset scenes/themes are allow-listed and validated; Neuro Tunnel and Asteroid Field built-ins select their matching 3D scenes |
| Desktop widget dashboard | Qt Quick QML components | Partial: live clock/date, calendar card, rotating quotes, system status, Now Playing, UI FPS meter and Pomodoro focus/break timer with progress; UI/runtime acceptance remains |
| Color Studio | C++ settings + QML | Partial: palette, metalness and roughness controls; full lighting editor remains |
| Weather effects | Qt Quick overlays and scene environment | Partial: rain/snow overlays and fog/aurora are now shared by studio preview and live wallpaper; volumetric effects and sun rays remain |
| Audio-reactive rendering | Qt Multimedia audio input + radix-2 FFT | Partial: bass/mid/high bands from the default input or Windows WASAPI render-loopback endpoint drive the 3D preview; loopback still requires Windows runtime/device testing |
| Now Playing metadata | Windows process window-title polling | Partial: best-effort metadata from common music/browser window titles; full SMTC session metadata remains |
| Display detection and selection | QGuiApplication + QScreen | Partial: connected screens, primary status, resolution and geometry |
| Multi-monitor live wallpaper / WorkerW | Win32 WorkerW + per-display Qt Quick 3D windows | Partial: start selected/all displays and stop all are wired; WorkerW parenting requires real Windows desktop testing |
| Auto-pause fullscreen apps and idle desktop | Win32 foreground-window and input-idle polling | Partial: fullscreen detection and 10-minute idle pause are wired; game-specific filtering remains |
| Shader editor | Qt Quick 3D CustomMaterial | Partial: apply-to-preview and `.frag` export are wired; actual shader validity/rendering must be runtime-tested on Windows and other graphics backends |
| Preview performance indicator | Qt Quick FrameAnimation | Partial: live smoothed frame-rate estimate replaces the previous hard-coded 60 FPS label; value measures the Qt Quick render loop, not a GPU benchmark |
| Post-processing | Qt Quick 3D ExtendedSceneEnvironment + QML overlays | Partial: persistent Glow/Bloom, vignette, color adjustments, CRT scanlines and animated glitch accents are wired in preview and live wallpaper; visual/performance testing remains |
| Scene texture import | QFileDialog + Qt Quick 3D Texture | Partial: PNG/JPEG/BMP/WebP texture import, persistence and primary-material binding in studio; the same texture and PBR material settings are now bound in live wallpaper |
| HDRI environment lighting | Qt Quick 3D SceneEnvironment lightProbe | Partial: persistent environment-map import and PBR light-probe binding in studio and live wallpaper; HDR/EXR decoding depends on installed Qt image plugins |
| Video export | Qt Multimedia QWindowCapture + QMediaRecorder | Partial: WebM/VP8 capture of the native app window with 30 FPS target; requires Windows FFmpeg backend and runtime acceptance test |
| System tray and Windows autostart | QSystemTrayIcon + current-user Run registry key | Partial: tray show/exit, close-to-tray and current-user autostart setting exist |
| Update checks and logs | Qt + Windows APIs | Partial: bounded log-tail reader, live Diagnostics page, copy-to-clipboard and open-log-folder actions; GitHub release checks ignore legacy CodeWall releases and compare numeric version components; publishing the first poidester release and testing the upgrade path remain pending |
| RU/EN localization | Qt Linguist | Partial: language selector and primary navigation/page headings; full translation catalog remains |
| Battery Eco profile | Win32 power status + Qt settings | Partial: automatically switches render quality to Eco on battery and restores the previous quality on AC; requires device test |
| Portable ZIP and per-user Windows installer | windeployqt + NSIS | CI build, deployment and packaging passed; clean-machine install/uninstall test remains |

## Feature registry

`FeatureFlags` reserves all 64 bits of a stable `uint64_t` registry. The original bits 0–15 are kept in place for settings compatibility. Registry names cover weather, audio, wallpaper hosting, scene families, post-effects, desktop widgets, hardware monitoring, power policies, color/material tools, history and capture. A registry entry is a switch contract, not proof that the corresponding subsystem is implemented; the table above remains the source of truth.

## Acceptance gates

1. Clean Windows x64 configure and Release build.
2. Launch test: no blank/black window; titlebar controls work.
3. Scene rendering and UI remain responsive together.
4. Shader compilation and rendering tested on actual Windows graphics hardware.
5. Feature-by-feature parity tests against the Electron reference.
6. Portable package and installer tested on a clean Windows environment.
7. Only after all gates pass, mark the native edition complete.
