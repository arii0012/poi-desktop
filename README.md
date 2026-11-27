# CodeWall 3D — Desktop

Cinematic live 3D desktop · Electron + React + Three.js + postprocessing

## Features

### Scenes & effects
- PBR Sphere · Planet · Ocean · Black Hole · Particles
- Post: Glitch, CRT, Bloom, Vignette
- Cameras: Orbit / Levitation / Breathing (audio-reactive)
- Color Studio

### Live wallpaper
- **Live mode** — fullscreen window behind desktop icons (per monitor)
- **Static mode** — capture / set image wallpaper
- Multi-monitor picker with start/stop per display

### Presets
- Save / load full scene state
- Export & import JSON for sharing

### Weather & day/night
- Open-Meteo integration (no API key)
- Geo or manual coordinates
- Auto / force day / force night
- Influences scene lighting

### Audio
- Reactive to mic / Stereo Mix (Spotify, Yandex Music…)

### Widgets
- Clock · Date · Music bars · FPS

### Shader editor
- Live fragment-shader editing with WebGL preview
- Apply custom shader to the session

### UX
- Welcome onboarding
- Success toasts
- Performance: Eco / Balance / Ultra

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

Push to `main` → Windows + Linux artifacts.
