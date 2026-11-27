import { useEffect, useState } from 'react';
import './WindowTitlebar.css';

export function WindowTitlebar() {
  const api = (window as any).codewall;
  const [maximized, setMaximized] = useState(false);

  useEffect(() => {
    api?.onWindowMaximized?.((value: boolean) => setMaximized(value));
  }, []);

  if (new URLSearchParams(window.location.search).has('wallpaper')) return null;

  return (
    <header className="window-titlebar">
      <div className="window-brand" aria-label="CodeWall 3D">
        <span className="window-brand-mark">C</span>
        <span>CodeWall <b>3D</b></span>
        <span className="window-brand-caption">DESKTOP STUDIO</span>
      </div>
      <div className="window-drag-region" />
      <div className="window-controls">
        <button className="window-control minimize" title="Свернуть" aria-label="Свернуть" onClick={() => api?.windowMinimize?.()}>
          <svg viewBox="0 0 12 12" aria-hidden="true"><path d="M2 6h8" /></svg>
        </button>
        <button className="window-control maximize" title={maximized ? 'Восстановить' : 'Развернуть'} aria-label={maximized ? 'Восстановить' : 'Развернуть'} onClick={() => api?.windowToggleMaximize?.()}>
          {maximized
            ? <svg viewBox="0 0 12 12" aria-hidden="true"><path d="M4 2h6v6M8 4H2v6h6V4" /></svg>
            : <svg viewBox="0 0 12 12" aria-hidden="true"><rect x="2" y="2" width="8" height="8" /></svg>}
        </button>
        <button className="window-control close" title="Закрыть" aria-label="Закрыть" onClick={() => api?.windowClose?.()}>
          <svg viewBox="0 0 12 12" aria-hidden="true"><path d="m3 3 6 6M9 3 3 9" /></svg>
        </button>
      </div>
    </header>
  );
}
