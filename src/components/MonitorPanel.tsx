import { useEffect, useState } from 'react';
import type { EngineState } from '../types';
import './Panel.css';

interface DisplayInfo {
  id: number;
  label: string;
  bounds: { x: number; y: number; width: number; height: number };
  primary: boolean;
}

interface Props {
  state: EngineState;
  onClose: () => void;
  onToast: (msg: string, sub?: string) => void;
}

export function MonitorPanel({ state, onClose, onToast }: Props) {
  const [displays, setDisplays] = useState<DisplayInfo[]>([]);
  const [active, setActive] = useState<string[]>([]);
  const [selected, setSelected] = useState<number | null>(null);
  const [mode, setMode] = useState<'live' | 'static'>('live');

  useEffect(() => {
    const api = (window as any).codewall;
    api?.getDisplays?.().then((list: DisplayInfo[]) => {
      setDisplays(list || []);
      if (list?.[0]) setSelected(list[0].id);
    });
    api?.wallpaperList?.().then((ids: string[]) => setActive(ids || []));
  }, []);

  const start = async () => {
    if (selected == null) return;
    const api = (window as any).codewall;
    if (mode === 'live' && api?.wallpaperStart) {
      const res = await api.wallpaperStart(selected, state);
      if (res?.ok) {
        setActive((a) => [...new Set([...a, String(selected)])]);
        onToast('Live wallpaper started', `Display ${selected}`);
      }
    } else if (api?.setWallpaper) {
      await api.setWallpaper();
      onToast('Static wallpaper set', `Display ${selected}`);
    }
  };

  const stop = async (id?: number) => {
    const api = (window as any).codewall;
    await api?.wallpaperStop?.(id ?? null);
    if (id != null) setActive((a) => a.filter((x) => x !== String(id)));
    else setActive([]);
    onToast('Wallpaper stopped');
  };

  return (
    <div className="panel-overlay" onClick={onClose}>
      <div className="panel glass wide" onClick={(e) => e.stopPropagation()}>
        <div className="panel-header">
          <h2>Monitors & Wallpaper</h2>
          <button className="panel-x" onClick={onClose}>×</button>
        </div>

        <div className="panel-section">
          <label className="panel-label">Mode</label>
          <div className="panel-row">
            <button
              className={`chip ${mode === 'live' ? 'on' : ''}`}
              onClick={() => setMode('live')}
            >
              Live (behind icons)
            </button>
            <button
              className={`chip ${mode === 'static' ? 'on' : ''}`}
              onClick={() => setMode('static')}
            >
              Static image
            </button>
          </div>
        </div>

        <div className="panel-section">
          <label className="panel-label">Displays</label>
          <div className="monitor-grid">
            {displays.map((d) => (
              <button
                key={d.id}
                className={`monitor-card ${selected === d.id ? 'selected' : ''} ${
                  active.includes(String(d.id)) ? 'running' : ''
                }`}
                onClick={() => setSelected(d.id)}
              >
                <div className="monitor-title">
                  {d.label || `Display ${d.id}`}
                  {d.primary && <span className="tag">Primary</span>}
                </div>
                <div className="monitor-meta">
                  {d.bounds.width}×{d.bounds.height}
                  {active.includes(String(d.id)) && ' · LIVE'}
                </div>
              </button>
            ))}
            {displays.length === 0 && (
              <div className="panel-empty">Open in Electron to detect monitors</div>
            )}
          </div>
        </div>

        <div className="panel-row end">
          <button className="btn-ghost sm" onClick={() => stop()}>
            Stop all
          </button>
          {selected != null && active.includes(String(selected)) && (
            <button className="btn-ghost sm" onClick={() => stop(selected)}>
              Stop selected
            </button>
          )}
          <button className="btn-primary sm" onClick={start}>
            {mode === 'live' ? 'Start Live Wallpaper' : 'Set Static Wallpaper'}
          </button>
        </div>
      </div>
    </div>
  );
}
