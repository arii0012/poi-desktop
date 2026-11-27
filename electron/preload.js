const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('codewall', {
  getDisplays: () => ipcRenderer.invoke('get-displays'),
  platform: process.platform,
});
