# CodeWall 3D — Desktop

Cinematic live 3D desktop experience · Electron + React + Three.js + postprocessing

## Features

- **Scenes:** PBR Sphere · Planet · Ocean · Black Hole (raymarch-style) · Particles
- **Post:** Glitch · CRT (chroma + noise) · Bloom · Vignette
- **Cameras:** Orbit · Levitation · Breathing (audio-reactive)
- **Color Studio** with hue slider & material modes
- **Audio reactive** (mic / Stereo Mix → Spotify, Yandex Music, etc.)
- **Widgets:** Clock · Date · Music bars · FPS
- **Welcome onboarding** + success toast when setting wallpaper
- Performance profiles: Eco / Balance / Ultra

## Run

```bash
npm install
npm run dev
```

## Build

```bash
npm run electron:build
```

## GitHub Actions

Push to `main` → Windows `.exe` + Linux AppImage artifacts.

## Audio from Spotify / Yandex

Windows: enable **Stereo Mix** (Sound settings → Recording) or use VB-Audio Cable, then turn on **Audio React** in the sidebar.
