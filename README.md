# CodeWall 3D — Desktop

## Features

### Live wallpaper (Windows WorkerW)
- Window parented under desktop icons (Progman / WorkerW)
- Per-monitor start/stop · Live or static mode · Pause (Ctrl+Space)

### Scenes
PBR Sphere · Planet · Ocean · Black Hole · Particles  
Weather: Aurora · Rain · Snow · Sun rays / dust · Fog (from weather code)

### Post & audio
Glitch · CRT · Bloom · Vignette · Audio reactive (Stereo Mix)

### Presets & sync
Save/load · JSON share · **Export all / Import bundle** (Dropbox/OneDrive folder)

### Tools
Color Studio · Shader Editor · Multi-monitor panel · Weather panel  
Widgets: clock, date, music bars, FPS  
**WebM export** (5s) · Hotkeys

### Hotkeys
| Shortcut | Action |
|----------|--------|
| Ctrl+→ / Ctrl+← | Next / prev preset |
| Ctrl+Space | Pause / resume |
| Ctrl+Shift+A | Toggle audio |
| Ctrl+S | Quick save preset |
| Ctrl+Shift+E | Export WebM |

## Run
```bash
npm install
npm run dev
```

## Build
```bash
npm run electron:build
```
