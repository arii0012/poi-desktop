# poidester Desktop v1.1

Full live wallpaper studio for Windows / Linux.

## Highlights
- Live wallpaper (WorkerW) · multi-monitor · auto-pause on games · dim under icons
- 12 built-in presets · user presets · JSON bundle sync
- Scenes: PBR, planet, ocean, black hole, particles, leaves, dust, **neuro tunnel**
- Weather + intensity sliders · clock day/night · aurora / rain / snow / rays
- Audio reactive · Now Playing (best effort)
- Color Studio · Shader editor · texture import
- WebM + timelapse export
- System tray · autostart · battery Eco · idle pause
- RU/EN · update check · logs in userData
- Portable + NSIS builds via electron-builder / GitHub Actions

## Hotkeys
Ctrl+H Quick Hub · Ctrl+←/→ presets · Ctrl+Space pause · Ctrl+S save · Ctrl+Shift+E video

## Run
```bash
npm install
npm run dev
```

## Build
```bash
npm run electron:build
```


## Native C++ edition (in active development)

A separate native implementation is being developed in [`native-cpp/`](native-cpp/). The Electron application remains at the repository root as the reference implementation; the native port does not replace it yet.

### Native Windows build

Requirements:
- Windows 10/11 x64
- Visual Studio 2022 C++ desktop workload (MSVC)
- CMake 3.24+
- Qt 6.8.3 MSVC 2022 64-bit with Quick, Quick Controls 2, Quick 3D, Widgets, Multimedia and ShaderTools

Configure and build from the repository root:

```powershell
cmake -S native-cpp -B native-cpp/build -DCMAKE_BUILD_TYPE=Release
cmake --build native-cpp/build --config Release --parallel
```

The Windows GitHub Actions workflow builds the native **poidester** application, verifies that its main window starts, deploys Qt runtime files, and publishes a portable ZIP and NSIS installer as the `poidester-Native-Windows-x64` artifact.

**Status:** the native Windows x64 CI build and packaging pass; a Windows launch smoke test is now part of CI and checks that the QML root window becomes visible. The native port is not yet feature-complete: see [`native-cpp/PORTING.md`](native-cpp/PORTING.md) for implemented, partial and pending capabilities and the remaining Windows runtime acceptance tests. A successful CI build does not by itself confirm desktop wallpaper hosting, rendering quality, audio capture or installer behavior on a user's machine.


## poidester native appearance and 3D studio

The native C++/Qt application includes the animated electric P logo, Liquid Glass and Black Aura appearance presets, and four navigation treatments (Glass, Dock, Pill, Gooey). Appearance preferences are saved locally.

The 3D Model Studio supports the built-in sphere, cube, torus, cylinder and cone, procedural scenes, GLB model import, smooth or voxel rendering, material roughness/metalness, model scale, rotation speed and light intensity. The Widgets dashboard includes a rolling task counter and the notification center uses animated list transitions.

The Windows workflow now includes a launch smoke test that prints QML startup diagnostics if the main window fails to load. A successful C++ compile alone is not treated as proof that the desktop window opens.
