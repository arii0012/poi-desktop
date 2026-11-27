const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('codewall', {
  platform: process.platform,
  getDisplays: () => ipcRenderer.invoke('get-displays'),
  setWallpaper: (dataUrl) => ipcRenderer.invoke('set-wallpaper', dataUrl),
  wallpaperStart: (displayId, preset) =>
    ipcRenderer.invoke('wallpaper-start', { displayId, preset }),
  wallpaperStop: (displayId) => ipcRenderer.invoke('wallpaper-stop', displayId),
  wallpaperList: () => ipcRenderer.invoke('wallpaper-list'),
  presetSaveDialog: (json) => ipcRenderer.invoke('preset-save-dialog', json),
  presetOpenDialog: () => ipcRenderer.invoke('preset-open-dialog'),
});
