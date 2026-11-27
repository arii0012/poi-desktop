/**
 * Windows WorkerW attachment — place browser window behind desktop icons.
 * Uses user32 FindWindow / SendMessage / SetParent (ffi-free via powershell + hwnd from Electron).
 *
 * Electron BrowserWindow.getNativeWindowHandle() returns HWND Buffer.
 */
const { execSync } = require('child_process');

function bufToHwnd(buf) {
  // 64-bit HWND as little-endian
  if (buf.length >= 8) {
    return buf.readBigUInt64LE(0).toString();
  }
  return buf.readUInt32LE(0).toString();
}

/**
 * Try to parent the Electron window under WorkerW (Progman path).
 * Returns { ok, method }.
 */
function attachToWorkerW(win) {
  if (process.platform !== 'win32') {
    return { ok: false, error: 'Windows only' };
  }

  try {
    const handleBuf = win.getNativeWindowHandle();
    const hwnd = bufToHwnd(handleBuf);

    // PowerShell + Add-Type P/Invoke — no native deps
    const ps = `
$code = @"
using System;
using System.Runtime.InteropServices;
public class Desk {
  [DllImport("user32.dll")] public static extern IntPtr FindWindow(string c, string n);
  [DllImport("user32.dll")] public static extern IntPtr FindWindowEx(IntPtr p, IntPtr c, string cn, string wn);
  [DllImport("user32.dll")] public static extern IntPtr SetParent(IntPtr h, IntPtr p);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
  [DllImport("user32.dll")] public static extern IntPtr SendMessageTimeout(IntPtr h, uint m, IntPtr w, IntPtr l, uint f, uint t, out IntPtr r);
  public static IntPtr GetWorkerW() {
    IntPtr progman = FindWindow("Progman", null);
    IntPtr res;
    SendMessageTimeout(progman, 0x052C, new IntPtr(0xD), new IntPtr(0x1), 0, 1000, out res);
    SendMessageTimeout(progman, 0x052C, IntPtr.Zero, IntPtr.Zero, 0, 1000, out res);
    IntPtr workerw = IntPtr.Zero;
    IntPtr shell = IntPtr.Zero;
    // Find WorkerW that hosts SHELLDLL_DefView
    IntPtr p = IntPtr.Zero;
    while (true) {
      p = FindWindowEx(IntPtr.Zero, p, "WorkerW", null);
      if (p == IntPtr.Zero) break;
      IntPtr def = FindWindowEx(p, IntPtr.Zero, "SHELLDLL_DefView", null);
      if (def != IntPtr.Zero) {
        workerw = FindWindowEx(IntPtr.Zero, p, "WorkerW", null);
        if (workerw == IntPtr.Zero) workerw = p;
        break;
      }
    }
    if (workerw == IntPtr.Zero) workerw = progman;
    return workerw;
  }
  public static bool Attach(long hwndVal) {
    IntPtr hwnd = new IntPtr(hwndVal);
    IntPtr worker = GetWorkerW();
    if (worker == IntPtr.Zero) return false;
    SetParent(hwnd, worker);
    ShowWindow(hwnd, 5);
    return true;
  }
}
"@
Add-Type -TypeDefinition $code -ErrorAction SilentlyContinue
[Desk]::Attach(${hwnd})
`;
    const out = execSync(
      `powershell -NoProfile -ExecutionPolicy Bypass -Command "${ps.replace(/"/g, '\\"')}"`,
      { timeout: 8000, encoding: 'utf8' }
    );
    const ok = String(out).toLowerCase().includes('true');
    return { ok, method: 'WorkerW', raw: String(out).trim() };
  } catch (e) {
    return { ok: false, error: String(e) };
  }
}

module.exports = { attachToWorkerW };
