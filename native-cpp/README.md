# poidester — Native Windows edition

This folder contains the C++20 / Qt 6 native desktop rewrite. The original Electron implementation remains in the repository as a behavioral reference and is not required to build this edition.

## Keyboard shortcuts

- `Ctrl+H`: open or close Quick Hub; `Ctrl+Shift+H`: hide or restore the studio controls.
- `Ctrl+Shift+N`: open the notification center.
- `Ctrl+Left` / `Ctrl+Right`: switch built-in presets.
- `Ctrl+Shift+A`: toggle microphone audio analysis.
- `Ctrl+Shift+E`: start or stop WebM recording.
- `Ctrl+Space`: pause or resume scene animation.
- `Ctrl+S`: save the current scene as a timestamped quick preset.
- `Ctrl+Z` / `Ctrl+Y`: undo / redo supported scene-setting changes.

## Requirements

- Windows 10/11 x64
- Qt 6.8.3 MSVC 2022 x64 with Quick, Quick Controls, Quick 3D, Widgets and Multimedia
- Visual Studio 2022 C++ build tools
- CMake 3.24 or newer

## Preview releases

Successful native Windows builds can be published as GitHub pre-releases. The release workflow runs only after the Windows build, Qt deployment, shader smoke test, portable ZIP packaging and NSIS installer packaging all succeed. Preview builds are not stable releases; test them before relying on them for daily use.

## Build from a Developer PowerShell

From the repository root:

```powershell
cmake -S native-cpp -B native-cpp/build -DCMAKE_PREFIX_PATH="$env:QT_ROOT"
cmake --build native-cpp/build --config Release --parallel
windeployqt --qmldir native-cpp/qml --release native-cpp/build/Release/poidester.exe
```

Set `QT_ROOT` to the Qt MSVC installation, for example `C:\Qt\6.8.3\msvc2022_64`.

The native Shader Lab applies Qt Quick 3D `CustomMaterial` fragment snippets directly to the preview sphere. Snippets define `void MAIN()` and can modify values such as `BASE_COLOR`, `EMISSIVE_COLOR`, `METALNESS`, and `ROUGHNESS`. They are stored under the application's writable data directory and can be exported as `.frag` source files. Qt Quick 3D compiles these snippets for the active graphics backend at render time. The CI separately smoke-tests the bundled `qsb.exe` shader baker.

## GitHub Actions packages

The `Native C++ Windows build` workflow builds the x64 application, deploys Qt runtime dependencies, smoke-tests the bundled shader baker, and publishes:

- `poidester-Native-Windows-x64.zip` — portable application
- `poidester-Setup-x64.exe` — per-user Windows installer

Download them from the Artifacts section of a successful workflow run.

## Diagnostics

Qt, QML and application diagnostic messages are written to
`logs/Poidester.log` inside Qt's application-local data directory
(the exact parent directory is selected by Windows/Qt for the current user).
The active log is rotated to `Poidester.log.1` when it exceeds 2 MiB.
If the log file cannot be opened, messages fall back to Qt's default message handler.
This is useful when reporting startup, QML or graphics-backend problems. The Diagnostics page shows the latest 350 lines, refreshes automatically while open, and can copy the log or open its containing folder.

## Current native features

- Frameless Qt Quick desktop UI with eleven selectable palettes (Liquid Glass, Black Aura, Midnight, Aurora, Neon Pulse, Minimal, Sunset Ember, Arctic, Graphite Lime, Rose Quartz and Oceanic), animated theme selection, RU/EN selector and window controls
- Qt Quick 3D preview scenes and weather overlays
- Persistent scene settings, custom JSON preset import/export and image texture import
- Audio input and Windows WASAPI playback-loopback analysis (bass / mid / high) driving the 3D preview
- Fullscreen-app and 10-minute idle auto-pause for live wallpapers
- Importable HDRI environment light probes for PBR scene lighting (format support depends on Qt image plugins)
- PBR material profiles with live metalness and roughness controls
- Scene/material undo and redo history with up to 100 snapshots
- Native app-window WebM/VP8 recording via Qt Multimedia (backend support must be available)
- Qt Quick 3D CustomMaterial editor with one-click Dither, Hologram, Liquid Light and Prism starter snippets, apply-to-preview and `.frag` source export
- Native Qt Quick 3D post-processing controls for Glow/Bloom, vignette and color adjustments via ExtendedSceneEnvironment
- CRT scanline and animated Glitch overlays with persistent toggles and intensity control in the studio and live wallpaper
- Battery-aware Eco rendering profile and best-effort Now Playing metadata for common Windows music/browser titles
- Display enumeration and Windows WorkerW wallpaper hosting controls
- Persistent scene selection shared between the studio and live wallpaper; expanded Neuro Tunnel and Asteroids 3D scenes
- System tray, close-to-tray behavior and current-user Windows autostart
- Ten selectable interface themes plus a dedicated Appearance Studio with a live sample card, custom accent picker, panel transparency, corner radius, interface scale and one-click reset
- Desktop widget dashboard with live clock/calendar, rotating thoughts, system status, Now Playing, FPS meter and a 25/5-minute Pomodoro timer with an animated comet progress dial. A dedicated layout editor reorders the actual dashboard grid, toggles widget visibility and persists the arrangement
- Searchable wallpaper gallery with fluid category tabs, flip-to-read cards, instant scene selection and persistent saved favorites
- Dedicated widget layout editor with persistent card ordering, per-widget visibility controls and a scrollable dashboard
- Dedicated Appearance Studio page with live style preview, ten theme swatches, accent color picker, glass/solid/outline surface treatments applied across the interface, geometry/transparency/scale sliders, compact/comfortable/spacious navigation density and reset controls
- Persistent notification center with a 100-entry local history, unread counter, category filters, mark-all-read and clear actions; startup, recording, completed tasks and workspace changes are recorded, wallpaper/capture errors are surfaced, and Quiet Mode suppresses new entries; new events also appear in animated dismissible toast cards with a shortcut to the full history
- Scrollable sidebar navigation so the expanded page list remains reachable on smaller window heights
- Persistent ambient layers: boids-like particles, animated beams, interactive grid, moving gradient, shooting stars, zigzag waves, cursor glow, plasma waves, flux lines, liquid glow clouds, luminous dot field and orbital rings; shared by studio and live wallpaper, with a saved global intensity control
- Animated Comet-style Pomodoro progress dial and a brightness-adjustable ambient-effects panel
- PC desktop preview frame with grid and rotating 3D-orbit layouts; discovers Start Menu shortcuts, supports icon visibility configuration and launches a shortcut on double-click. It can optionally copy a shortcut file to the real Windows desktop and only removes shortcuts that poidester itself created
- Productivity panel with Gaming / Study / Work / Relax workspace profiles, persistent notes and tasks, minimal mode (`Ctrl+Shift+M`) with an on-screen restore control, restored workspace profiles and Quick Actions links to relevant Windows Settings pages. Quick Actions open Settings pages rather than silently changing OS radios or hardware state
- Electric animated app mark, hover-magnified gradient brand text, animated hover-sweep action buttons and fluid sliding category tabs in the wallpaper gallery

The PC desktop preview is an interactive mock-up, not a virtual machine or a replacement for the Windows desktop. It lists Start Menu shortcuts that Windows exposes through Qt and opens the selected shortcut through the Windows shell. Some advanced Electron features are still being ported. See [PORTING.md](PORTING.md) for the feature-by-feature status. WorkerW behavior, audio device behavior, recording, and installer startup/uninstall flows still require real-device smoke testing; a successful CI build alone does not certify those runtime behaviors.


## Interactive 3D Model Viewer

The 3D Model Studio uses Qt Quick 3D AssetUtils RuntimeLoader to load user-selected glTF 2.0 assets directly at runtime (.glb and .gltf). Imported assets are framed from their loaded bounds, and the viewer supports mouse orbit, wheel zoom, automatic rotation with a configurable delay and speed, floating motion, a receiving floor with soft shadow mapping, contact-shadow opacity, environment intensity, exposure, vertical offset and model scale. These settings are saved in the user's poidester preferences.

The RuntimeLoader status and load errors are shown in the studio rather than treating a selected file as a successfully loaded model. As with any 3D asset importer, only open model files from sources you trust.


### Built-in 3D asset library

The native model studio now bundles original glTF furniture and decor assets: a two-seat sofa, lounge armchair, low coffee table, adjustable desk lamp, indoor potted plant, modular bookshelf, floor speaker, bar stool and sculptural vase. These are separate multi-mesh glTF 2.0 scenes with independent vertex/index buffers and PBR materials, loaded through the same interactive RuntimeLoader viewer as user imports. Model selection is persisted and the viewer applies bounds-based framing, orbit, zoom, auto-rotation, floating, floor alignment and contact shadows to every asset.
