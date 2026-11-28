# CodeWall 3D — Native C++ edition

This folder is the isolated native rewrite. The existing Electron application remains untouched while the C++ port is developed and verified.

## Stack
- C++20 / Qt 6.6+
- Qt Quick + QML for the interface
- Qt Quick 3D for the native 3D viewport
- CMake for reproducible builds
- QSettings for persistent user preferences

## Build on Windows
Install Qt 6.6 or newer with **MSVC 2022 64-bit** (or MinGW 64-bit), including Qt Quick, Qt Quick Controls, Qt Quick 3D and Qt Shader Tools. Then:

```powershell
cmake -S native-cpp -B native-cpp/build -DCMAKE_PREFIX_PATH="C:/Qt/6.8.3/msvc2022_64"
cmake --build native-cpp/build --config Release
```

## Current port status
The first native foundation provides a frameless rounded desktop window, native minimize/maximize/close actions, a Qt Quick 3D preview, navigation shell, scene selector, performance selector, and persistent theme/language/performance settings.

The remaining Electron features are being ported incrementally; this is not yet a feature-complete replacement. See [PORTING.md](PORTING.md).
