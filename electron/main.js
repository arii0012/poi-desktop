const { app, BrowserWindow, ipcMain, screen, dialog, Tray, Menu, nativeImage, powerMonitor } = require('electron');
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
const { getNowPlaying } = require('./nowPlaying');

const isDev = !app.isPackaged;
let mainWindow = null;
let tray = null;

const logDir = path.join(app.getPath('userData'), 'logs');
function log(msg) {
  try {
    fs.mkdirSync(logDir, { recursive: true });
    fs.appendFileSync(path.join(logDir, 'poidester.log'), `[${new Date().toISOString()}] ${msg}\n`);
  } catch (_) {}
}

function createWindow() {
  const { width, height } = screen.getPrimaryDisplay().workAreaSize;
  mainWindow = new BrowserWindow({
    width: Math.min(1440, width),
    height: Math.min(920, height),
    minWidth: 960,
    minHeight: 640,
    frame: false,
    // Use an opaque native window: transparent Electron windows can render blank on some Windows GPU/driver combinations.
    hasShadow: true,
    autoHideMenuBar: true,
    backgroundColor: '#0a0c14',
    show: true,
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
    },
  });

  mainWindow.setMenuBarVisibility(false);
  if (isDev) mainWindow.loadURL('http://localhost:5173');
  else mainWindow.loadFile(path.join(__dirname, '../dist/index.html'));

  mainWindow.on('maximize', () => mainWindow?.webContents.send('window-maximized', true));
  mainWindow.on('unmaximize', () => mainWindow?.webContents.send('window-maximized', false));

  mainWindow.once('ready-to-show', () => {
    if (mainWindow && !mainWindow.isVisible()) mainWindow.show();
    mainWindow?.focus();
    log('main window ready');
  });

  mainWindow.webContents.on('did-fail-load', (_event, code, description, validatedURL) => {
    log(`renderer load failed: ${code} ${description} (${validatedURL})`);
  });
  mainWindow.webContents.on('render-process-gone', (_event, details) => {
    log(`renderer process gone: ${JSON.stringify(details)}`);
  });

  mainWindow.on('close', (e) => {
    if (tray && process.platform === 'win32') {
      e.preventDefault();
      mainWindow.hide();
    }
  });

  mainWindow.on('closed', () => { mainWindow = null; });
}

function createTray() {
  try {
    const img = nativeImage.createEmpty();
    tray = new Tray(img);
    tray.setToolTip('poidester');
    const menu = Menu.buildFromTemplate([
      { label: 'Open poidester', click: () => { if (mainWindow) { mainWindow.show(); mainWindow.focus(); } else createWindow(); } },
      { label: 'Pause wallpaper', click: () => setWallpaperPaused(null, true) },
      { label: 'Resume wallpaper', click: () => setWallpaperPaused(null, false) },
      { type: 'separator' },
      { label: 'Quit', click: () => { tray = null; app.exit(0); } },
    ]);
    tray.setContextMenu(menu);
    tray.on('double-click', () => mainWindow?.show());
  } catch (e) {
    log('tray failed: ' + e);
  }
}

app.whenReady().then(() => {
  Menu.setApplicationMenu(null);
  createWindow();
  createTray();

  startGamePauseWatch((isFullscreen) => {
    setWallpaperPaused(null, isFullscreen);
    mainWindow?.webContents.send('game-fullscreen', isFullscreen);
  });

  powerMonitor.on('on-battery', () => {
    mainWindow?.webContents.send('power-battery', true);
    log('on battery');
  });
  powerMonitor.on('on-ac', () => {
    mainWindow?.webContents.send('power-battery', false);
    log('on AC');
  });
  powerMonitor.on('suspend', () => setWallpaperPaused(null, true));
  powerMonitor.on('resume', () => setWallpaperPaused(null, false));

  // Idle pause after 10 min
  setInterval(() => {
    try {
      const idle = powerMonitor.getSystemIdleTime();
      if (idle > 600) {
        setWallpaperPaused(null, true);
        mainWindow?.webContents.send('system-idle', true);
      }
    } catch (_) {}
  }, 60000);
});

app.on('window-all-closed', () => {
  // keep tray
});

app.on('activate', () => {
  if (BrowserWindow.getAllWindows().length === 0) createWindow();
});

app.on('before-quit', () => {
  stopLiveWallpaper(null);
  stopGamePauseWatch();
});

process.on('uncaughtException', (e) => log('uncaught: ' + e));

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

ipcMain.handle('wallpaper-start', (_e, { displayId, preset }) => startLiveWallpaper(displayId, isDev, preset));
ipcMain.handle('wallpaper-stop', (_e, displayId) => stopLiveWallpaper(displayId ?? null));
ipcMain.handle('wallpaper-list', () => listWallpaperWindows());
ipcMain.handle('wallpaper-pause', (_e, { displayId, paused }) => setWallpaperPaused(displayId, paused));

ipcMain.handle('set-wallpaper', async (_event, dataUrl) => {
  try {
    const tmpDir = app.getPath('temp');
    const filePath = path.join(tmpDir, 'poidester-wallpaper.png');
    if (dataUrl && typeof dataUrl === 'string' && dataUrl.startsWith('data:image')) {
      const base64 = dataUrl.replace(/^data:image\/\w+;base64,/, '');
      fs.writeFileSync(filePath, Buffer.from(base64, 'base64'));
    } else return { ok: true, mode: 'live-window' };
    if (process.platform === 'win32') {
      await new Promise((resolve, reject) => {
        const escaped = filePath.replace(/\\/g, '\\\\');
        const ps = `Add-Type -TypeDefinition 'using System.Runtime.InteropServices; public class Wallpaper { [DllImport("user32.dll", SetLastError=true)] public static extern bool SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni); }'; [Wallpaper]::SystemParametersInfo(20, 0, '${escaped}', 3)`;
        exec(`powershell -NoProfile -Command "${ps}"`, (err) => (err ? reject(err) : resolve(null)));
      });
    }
    return { ok: true, path: filePath };
  } catch (e) {
    log('set-wallpaper error ' + e);
    return { ok: false, error: String(e) };
  }
});

ipcMain.handle('preset-save-dialog', async (_e, json) => {
  const { filePath, canceled } = await dialog.showSaveDialog(mainWindow, {
    title: 'Save poidester preset',
    defaultPath: 'poidester-preset.json',
    filters: [{ name: 'JSON', extensions: ['json'] }],
  });
  if (canceled || !filePath) return { ok: false };
  fs.writeFileSync(filePath, json, 'utf8');
  return { ok: true, path: filePath };
});

ipcMain.handle('preset-open-dialog', async () => {
  const { filePaths, canceled } = await dialog.showOpenDialog(mainWindow, {
    title: 'Load poidester preset',
    filters: [{ name: 'JSON', extensions: ['json'] }],
    properties: ['openFile'],
  });
  if (canceled || !filePaths?.[0]) return { ok: false };
  return { ok: true, data: fs.readFileSync(filePaths[0], 'utf8'), path: filePaths[0] };
});

ipcMain.handle('set-autostart', (_e, enabled) => {
  app.setLoginItemSettings({ openAtLogin: !!enabled, path: process.execPath });
  return { ok: true };
});

ipcMain.handle('get-autostart', () => {
  return app.getLoginItemSettings().openAtLogin;
});

ipcMain.handle('get-now-playing', () => getNowPlaying());

ipcMain.handle('open-texture-dialog', async () => {
  const { filePaths, canceled } = await dialog.showOpenDialog(mainWindow, {
    title: 'Import texture / HDRI',
    filters: [{ name: 'Images', extensions: ['png', 'jpg', 'jpeg', 'hdr', 'exr', 'webp'] }],
    properties: ['openFile'],
  });
  if (canceled || !filePaths?.[0]) return { ok: false };
  const buf = fs.readFileSync(filePaths[0]);
  const ext = path.extname(filePaths[0]).toLowerCase();
  const mime = ext === '.png' ? 'image/png' : ext === '.webp' ? 'image/webp' : 'image/jpeg';
  return { ok: true, dataUrl: `data:${mime};base64,${buf.toString('base64')}`, path: filePaths[0] };
});


ipcMain.handle('window-minimize', () => {
  if (mainWindow && !mainWindow.isDestroyed()) mainWindow.minimize();
  return true;
});
ipcMain.handle('window-toggle-maximize', () => {
  if (!mainWindow || mainWindow.isDestroyed()) return false;
  if (mainWindow.isMaximized()) mainWindow.unmaximize();
  else mainWindow.maximize();
  return mainWindow.isMaximized();
});
ipcMain.handle('window-close', () => {
  if (mainWindow && !mainWindow.isDestroyed()) mainWindow.close();
  return true;
});


// Open only explicitly requested external http(s) links in the user's default browser.
const { shell } = require('electron');
ipcMain.handle('open-external', async (_event, target) => {
  if (typeof target !== 'string') return false;
  let parsed;
  try { parsed = new URL(target); } catch { return false; }
  if (parsed.protocol !== 'https:' && parsed.protocol !== 'http:') return false;
  await shell.openExternal(parsed.toString());
  return true;
});
