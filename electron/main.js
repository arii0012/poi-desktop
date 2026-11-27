const { app, BrowserWindow, ipcMain, screen, dialog } = require('electron');
const path = require('path');
const fs = require('fs');
const { exec } = require('child_process');
const {
  startLiveWallpaper,
  stopLiveWallpaper,
  listWallpaperWindows,
  setWallpaperPaused,
} = require('./wallpaper');
const { startGamePauseWatch, stopGamePauseWatch } = require('./gamePause');

const isDev = !app.isPackaged;
let mainWindow = null;

function createWindow() {
  const { width, height } = screen.getPrimaryDisplay().workAreaSize;

  mainWindow = new BrowserWindow({
    width: Math.min(1440, width),
    height: Math.min(920, height),
    minWidth: 960,
    minHeight: 640,
    backgroundColor: '#0a0c14',
    titleBarStyle: process.platform === 'darwin' ? 'hiddenInset' : 'default',
    show: false,
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
    },
  });

  if (isDev) {
    mainWindow.loadURL('http://localhost:5173');
  } else {
    mainWindow.loadFile(path.join(__dirname, '../dist/index.html'));
  }

  mainWindow.once('ready-to-show', () => mainWindow.show());
  mainWindow.on('closed', () => {
    mainWindow = null;
  });
}

app.whenReady().then(() => {
  createWindow();
  startGamePauseWatch((isFullscreen) => {
    setWallpaperPaused(null, isFullscreen);
    if (mainWindow && !mainWindow.isDestroyed()) {
      mainWindow.webContents.send('game-fullscreen', isFullscreen);
    }
  });
});

app.on('window-all-closed', () => {
  stopLiveWallpaper(null);
  stopGamePauseWatch();
  if (process.platform !== 'darwin') app.quit();
});

app.on('activate', () => {
  if (BrowserWindow.getAllWindows().length === 0) createWindow();
});

// --- Displays ---
ipcMain.handle('get-displays', () => {
  const primary = screen.getPrimaryDisplay();
  return screen.getAllDisplays().map((d) => ({
    id: d.id,
    label: d.label || `Display ${d.id}`,
    bounds: d.bounds,
    workArea: d.workArea,
    scaleFactor: d.scaleFactor,
    primary: d.id === primary.id,
  }));
});

// --- Live wallpaper ---
ipcMain.handle('wallpaper-start', (_e, { displayId, preset }) => {
  return startLiveWallpaper(displayId, isDev, preset);
});

ipcMain.handle('wallpaper-stop', (_e, displayId) => {
  return stopLiveWallpaper(displayId ?? null);
});

ipcMain.handle('wallpaper-list', () => listWallpaperWindows());

ipcMain.handle('wallpaper-pause', (_e, { displayId, paused }) => setWallpaperPaused(displayId, paused));

// --- Static wallpaper image ---
ipcMain.handle('set-wallpaper', async (_event, dataUrl) => {
  try {
    const tmpDir = app.getPath('temp');
    const filePath = path.join(tmpDir, 'codewall-wallpaper.png');

    if (dataUrl && typeof dataUrl === 'string' && dataUrl.startsWith('data:image')) {
      const base64 = dataUrl.replace(/^data:image\/\w+;base64,/, '');
      fs.writeFileSync(filePath, Buffer.from(base64, 'base64'));
    } else {
      return { ok: true, mode: 'live-window' };
    }

    if (process.platform === 'win32') {
      await new Promise((resolve, reject) => {
        const escaped = filePath.replace(/\\/g, '\\\\');
        const ps = `Add-Type -TypeDefinition 'using System.Runtime.InteropServices; public class Wallpaper { [DllImport("user32.dll", SetLastError=true)] public static extern bool SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni); }'; [Wallpaper]::SystemParametersInfo(20, 0, '${escaped}', 3)`;
        exec(`powershell -NoProfile -Command "${ps}"`, (err) => (err ? reject(err) : resolve(null)));
      });
    } else if (process.platform === 'darwin') {
      await new Promise((resolve, reject) => {
        exec(
          `osascript -e 'tell application "System Events" to set picture of every desktop to "${filePath}"'`,
          (err) => (err ? reject(err) : resolve(null))
        );
      });
    } else {
      await new Promise((resolve, reject) => {
        exec(
          `gsettings set org.gnome.desktop.background picture-uri "file://${filePath}"`,
          (err) => (err ? reject(err) : resolve(null))
        );
      });
    }
    return { ok: true, path: filePath };
  } catch (e) {
    return { ok: false, error: String(e) };
  }
});

// --- Preset file dialogs ---
ipcMain.handle('preset-save-dialog', async (_e, json) => {
  const { filePath, canceled } = await dialog.showSaveDialog(mainWindow, {
    title: 'Save CodeWall Preset',
    defaultPath: 'codewall-preset.json',
    filters: [{ name: 'JSON', extensions: ['json'] }],
  });
  if (canceled || !filePath) return { ok: false };
  fs.writeFileSync(filePath, json, 'utf8');
  return { ok: true, path: filePath };
});

ipcMain.handle('preset-open-dialog', async () => {
  const { filePaths, canceled } = await dialog.showOpenDialog(mainWindow, {
    title: 'Load CodeWall Preset',
    filters: [{ name: 'JSON', extensions: ['json'] }],
    properties: ['openFile'],
  });
  if (canceled || !filePaths?.[0]) return { ok: false };
  const data = fs.readFileSync(filePaths[0], 'utf8');
  return { ok: true, data, path: filePaths[0] };
});
