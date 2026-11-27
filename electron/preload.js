const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('codewall', {
  platform: process.platform,
  getDisplays: () => ipcRenderer.invoke('get-displays'),
  setWallpaper: (dataUrl) => ipcRenderer.invoke('set-wallpaper', dataUrl),
  wallpaperStart: (displayId, preset) => ipcRenderer.invoke('wallpaper-start', { displayId, preset }),
  wallpaperStop: (displayId) => ipcRenderer.invoke('wallpaper-stop', displayId),
  wallpaperList: () => ipcRenderer.invoke('wallpaper-list'),
  wallpaperPause: (displayId, paused) => ipcRenderer.invoke('wallpaper-pause', { displayId, paused }),
  presetSaveDialog: (json) => ipcRenderer.invoke('preset-save-dialog', json),
  presetOpenDialog: () => ipcRenderer.invoke('preset-open-dialog'),
  setAutostart: (enabled) => ipcRenderer.invoke('set-autostart', enabled),
  getAutostart: () => ipcRenderer.invoke('get-autostart'),
  getNowPlaying: () => ipcRenderer.invoke('get-now-playing'),
  openTextureDialog: () => ipcRenderer.invoke('open-texture-dialog'),
  onWallpaperPause: (cb) => ipcRenderer.on('wallpaper-pause', (_e, v) => cb(v)),
  onGameFullscreen: (cb) => ipcRenderer.on('game-fullscreen', (_e, v) => cb(v)),
  onPowerBattery: (cb) => ipcRenderer.on('power-battery', (_e, v) => cb(v)),
  onSystemIdle: (cb) => ipcRenderer.on('system-idle', (_e, v) => cb(v)),
});
