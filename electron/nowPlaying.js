const { exec } = require('child_process');

/** Windows SMTC via powershell (best effort) */
function getNowPlaying() {
  return new Promise((resolve) => {
    if (process.platform !== 'win32') {
      resolve(null);
      return;
    }
    const ps = `
try {
  $s = Get-Process | Where-Object { $_.MainWindowTitle -match 'Spotify|Yandex|Chrome|Edge|Firefox|Music' } | Select-Object -First 1
  if ($s -and $s.MainWindowTitle) {
    $title = $s.MainWindowTitle
    # Spotify format: "Artist - Track - Spotify"
    if ($title -match '^(.*) - (.*) - Spotify') {
      Write-Output ("PLAYING|" + $matches[1] + "|" + $matches[2])
    } else {
      Write-Output ("PLAYING||" + $title)
    }
  } else { Write-Output "NONE" }
} catch { Write-Output "NONE" }
`;
    exec(
      `powershell -NoProfile -Command "${ps.replace(/"/g, '\\"')}"`,
      { timeout: 2500 },
      (err, stdout) => {
        if (err) return resolve(null);
        const line = String(stdout).trim();
        if (!line.startsWith('PLAYING|')) return resolve(null);
        const parts = line.split('|');
        resolve({
          playing: true,
          artist: parts[1] || '',
          title: parts[2] || 'Unknown',
        });
      }
    );
  });
}

module.exports = { getNowPlaying };
