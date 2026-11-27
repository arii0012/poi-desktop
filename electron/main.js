const { app, BrowserWindow, ipcMain, screen } = require('electron');
const path = require('path');
const fs = require('fs');
const { exec } = require('child_process');

const isDev = !app.isPackaged;
let mainWindow = null;

function createWindow() {
  const { width, height } = screen.getPrimaryDisplay().workAreaSize;

  mainWindow = new BrowserWindow({
    width: Math.min(1400, width),
    height: Math.min(900, height),
    minWidth: 960,
    minHeight: 640,
    backgroundColor: '#0a0c14',
    titleBarStyle: process.platform === 'darwin' ? 'hiddenInset' : 'default',
    frame: true,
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

  mainWindow.once('ready-to-show', () => {
    mainWindow.show();
  });

  mainWindow.on('closed', () => {
    mainWindow = null;
  });
}

app.whenReady().then(createWindow);

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});

app.on('activate', () => {
  if (BrowserWindow.getAllWindows().length === 0) createWindow();
});

ipcMain.handle('get-displays', () => {
  return screen.getAllDisplays().map((d) => ({
    id: d.id,
    bounds: d.bounds,
    scaleFactor: d.scaleFactor,
  }));
});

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
        const ps = `Add-Type -TypeDefinition 'using System.Runtime.InteropServices; public class Wallpaper { [DllImport(\"user32.dll\", SetLastError=true)] public static extern bool SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni); }'; [Wallpaper]::SystemParametersInfo(20, 0, '${escaped}', 3)`;
        exec(`powershell -NoProfile -Command "${ps}"`, (err) => {
          if (err) reject(err);
          else resolve(null);
        });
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
