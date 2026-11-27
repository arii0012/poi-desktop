const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('codewall', {
  getDisplays: () => ipcRenderer.invoke('get-displays'),
  setWallpaper: (dataUrl) => ipcRenderer.invoke('set-wallpaper', dataUrl),
  platform: process.platform,
});
