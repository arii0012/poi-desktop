/**
 * Live wallpaper worker window helpers (Windows-focused).
 * Creates a borderless fullscreen window behind desktop icons.
 */
const { BrowserWindow, screen } = require('electron');
const path = require('path');

let wallpaperWindows = new Map(); // displayId -> BrowserWindow

function setBehindDesktop(win) {
  if (process.platform !== 'win32') {
    // On other platforms: just fullscreen always-on-bottom
    win.setAlwaysOnTop(false);
    return;
  }
  try {
    // HWND_BOTTOM via setAlwaysOnTop levels isn't enough;
    // electron-as-wallpaper style: lowest z-order
    win.setAlwaysOnTop(false);
    win.setSkipTaskbar(true);
    win.setMenuBarVisibility(false);
  } catch (_) {}
}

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
  setBehindDesktop(win);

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
    setBehindDesktop(win);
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

  win.on('closed', () => {
    wallpaperWindows.delete(String(display.id));
  });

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

module.exports = {
  startLiveWallpaper,
  stopLiveWallpaper,
  listWallpaperWindows,
};
