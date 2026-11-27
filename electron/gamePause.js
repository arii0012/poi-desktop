/**
 * Detect fullscreen exclusive apps on Windows and signal pause.
 * Polls foreground window bounds vs screen size every 2s.
 */
const { screen } = require('electron');
const { exec } = require('child_process');

let timer = null;

function isFullscreenForeground() {
  return new Promise((resolve) => {
    if (process.platform !== 'win32') {
      resolve(false);
      return;
    }
    const ps = `
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class FG {
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
  public static int[] Size() {
    var h = GetForegroundWindow();
    RECT r; GetWindowRect(h, out r);
    return new int[]{ r.R - r.L, r.B - r.T };
  }
}
"@
$s = [FG]::Size()
Write-Output ($s[0].ToString() + "x" + $s[1].ToString())
`;
    exec(
      `powershell -NoProfile -ExecutionPolicy Bypass -Command "${ps.replace(/"/g, '\\"')}"`,
      { timeout: 3000 },
      (err, stdout) => {
        if (err) return resolve(false);
        const m = String(stdout).trim().match(/(\d+)x(\d+)/);
        if (!m) return resolve(false);
        const fw = +m[1], fh = +m[2];
        const disp = screen.getPrimaryDisplay();
        const { width, height } = disp.size;
        // nearly fullscreen
        resolve(fw >= width - 2 && fh >= height - 2);
      }
    );
  });
}

function startGamePauseWatch(onChange) {
  stopGamePauseWatch();
  let last = false;
  timer = setInterval(async () => {
    const fs = await isFullscreenForeground();
    if (fs !== last) {
      last = fs;
      onChange(fs);
    }
  }, 2000);
}

function stopGamePauseWatch() {
  if (timer) clearInterval(timer);
  timer = null;
}

module.exports = { startGamePauseWatch, stopGamePauseWatch };
