const { BrowserWindow, screen } = require('electron');
const path = require('path');
const { attachToWorkerW } = require('./workerw');

let wallpaperWindows = new Map();

function createWallpaperWindow(display, isDev, presetPayload) {
  const { x, y, width, height } = display.bounds;

  const win = new BrowserWindow({
    x,
    y,
    width,
    height,
    frame: false,
    transparent: false,
    resizable: false,
    movable: false,
    minimizable: false,
    maximizable: false,
    fullscreen: false,
    skipTaskbar: true,
    focusable: false,
    hasShadow: false,
    backgroundColor: '#06080f',
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
      backgroundThrottling: false,
    },
  });

  win.setMenuBarVisibility(false);

  const qs = presetPayload
    ? `?wallpaper=1&preset=${encodeURIComponent(JSON.stringify(presetPayload))}`
    : '?wallpaper=1';

  if (isDev) {
    win.loadURL(`http://localhost:5173/${qs}`);
  } else {
    win.loadFile(path.join(__dirname, '../dist/index.html'), {
      search: qs.replace('?', ''),
    });
  }

  win.webContents.on('did-finish-load', () => {
    win.showInactive();
    // Attach under desktop icons (Windows WorkerW)
    const result = attachToWorkerW(win);
    win.webContents.send('wallpaper-attach-result', result);
  });

  return win;
}

function startLiveWallpaper(displayId, isDev, presetPayload) {
  stopLiveWallpaper(displayId);
  const displays = screen.getAllDisplays();
  const display =
    displays.find((d) => String(d.id) === String(displayId)) ||
    screen.getPrimaryDisplay();
  const win = createWallpaperWindow(display, isDev, presetPayload);
  wallpaperWindows.set(String(display.id), win);
  win.on('closed', () => wallpaperWindows.delete(String(display.id)));
  return { ok: true, displayId: display.id };
}

function stopLiveWallpaper(displayId) {
  if (displayId != null) {
    const win = wallpaperWindows.get(String(displayId));
    if (win && !win.isDestroyed()) win.close();
    wallpaperWindows.delete(String(displayId));
  } else {
    for (const [, win] of wallpaperWindows) {
      if (!win.isDestroyed()) win.close();
    }
    wallpaperWindows.clear();
  }
  return { ok: true };
}

function listWallpaperWindows() {
  return [...wallpaperWindows.keys()];
}

function setWallpaperPaused(displayId, paused) {
  const targets =
    displayId != null
      ? [wallpaperWindows.get(String(displayId))].filter(Boolean)
      : [...wallpaperWindows.values()];
  for (const win of targets) {
    if (win && !win.isDestroyed()) {
      win.webContents.send('wallpaper-pause', !!paused);
    }
  }
  return { ok: true };
}

module.exports = {
  startLiveWallpaper,
  stopLiveWallpaper,
  listWallpaperWindows,
  setWallpaperPaused,
};
