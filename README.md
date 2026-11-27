# CodeWall 3D — Desktop

Beautiful live 3D desktop experience built with **Electron + React + Three.js**.

## Features

- Real-time PBR sphere with full Color Studio (hue, roughness, metalness, emission)
- Camera modes: Orbit / Levitation / Breathing
- Scenes: PBR Sphere, Particles, Black Hole (disc)
- Post-effect toggles (ASCII, Glitch, CRT — ready for expansion)
- Glassy sidebar with spring feel and help dialogs
- Performance profiles: Eco / Balance / Ultra

## Quick start

```bash
npm install
npm run dev
```

## Build installer

```bash
npm run electron:build
```

Output appears in `release/`.

## Stack

- Electron 33
- Vite 5 + React 18 + TypeScript
- Three.js 0.170

## Project structure

```
electron/          main + preload
src/
  components/      UI + SceneCanvas
  styles/
  types.ts
```
