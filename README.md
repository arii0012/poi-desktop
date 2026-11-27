# CodeWall 3D — Desktop (v1)

Cinematic live 3D desktop wallpaper studio.

## Complete feature set

### Wallpaper engine
- **Live mode** via Windows WorkerW (under desktop icons)
- Static image mode
- Multi-monitor start/stop
- **Auto-pause** when fullscreen game/app detected
- **Dim under icons** for readability
- Pause hotkey (Ctrl+Space)

### Scenes
- PBR Sphere · Planet · Ocean · Black Hole · Particles
- **Autumn leaves** · **Dust**
- Weather-driven: Aurora, rain, snow, sun rays, fog

### Weather
- Open-Meteo (no API key)
- Geo / manual coords
- Day/night auto or forced
- **Intensity sliders**: precip, aurora, wind, sun rays

### Post & audio
- Glitch · CRT · Bloom · Vignette
- Audio reactive (Stereo Mix → Spotify / Yandex Music)

### Studio tools
- Color Sphere Studio
- Shader editor with live preview
- Presets + JSON share + **bundle sync** (cloud folder)
- Widgets: clock, date, music bars, FPS
- Welcome onboarding + toasts

### Export
- WebM 5s
- **Timelapse 20s** (8× camera speed)

### Hotkeys
Ctrl+←/→ presets · Ctrl+Space pause · Ctrl+S save · Ctrl+Shift+A audio · Ctrl+Shift+E video

## Run
```bash
npm install
npm run dev
```

## Build
```bash
npm run electron:build
```

GitHub Actions builds Windows + Linux artifacts on push to main.
