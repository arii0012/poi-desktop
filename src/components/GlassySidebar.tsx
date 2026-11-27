import { useState } from 'react';
import type { FeatureFlags, PerformanceProfile } from '../types';
import './GlassySidebar.css';

interface Props {
  features: FeatureFlags;
  performance: PerformanceProfile;
  onToggleFeature: (key: keyof FeatureFlags) => void;
  onPerformanceChange: (p: PerformanceProfile) => void;
  onHelp: (id: string) => void;
  onOpenColorStudio: () => void;
  onSetWallpaper: () => void;
  settingWallpaper: boolean;
}

const ITEMS: { id: keyof FeatureFlags | 'color' | 'perf'; label: string; icon: string }[] = [
  { id: 'camOrbit', label: 'Orbit', icon: '🔄' },
  { id: 'camLevitation', label: 'Float', icon: '🌊' },
  { id: 'camBreathing', label: 'Pulse', icon: '💓' },
  { id: 'postAscii', label: 'ASCII', icon: '🔤' },
  { id: 'postGlitch', label: 'Glitch', icon: '📺' },
  { id: 'postCrt', label: 'CRT', icon: '🖥️' },
  { id: 'sceneBlackhole', label: 'Black Hole', icon: '🕳️' },
  { id: 'sceneParticles', label: 'Particles', icon: '✨' },
  { id: 'scenePbr', label: 'PBR Sphere', icon: '🔮' },
  { id: 'color', label: 'Color Studio', icon: '🎨' },
  { id: 'perf', label: 'Performance', icon: '⚡' },
];

export function GlassySidebar({
  features,
  performance,
  onToggleFeature,
  onPerformanceChange,
  onHelp,
  onOpenColorStudio,
  onSetWallpaper,
  settingWallpaper,
}: Props) {
  const [open, setOpen] = useState(true);

  return (
    <aside className={`sidebar ${open ? 'open' : 'closed'}`}>
      <button className="sidebar-toggle" onClick={() => setOpen((v) => !v)} title="Toggle panel">
        {open ? '›' : '‹'}
      </button>

      <div className="sidebar-inner glass">
        <div className="sidebar-header">
          <span className="logo">CodeWall</span>
          <span className="badge">3D</span>
        </div>

        <nav className="sidebar-nav">
          {ITEMS.map((item) => {
            const isFeature = item.id in features;
            const active = isFeature
              ? features[item.id as keyof FeatureFlags]
              : item.id === 'color';

            return (
              <div key={item.id} className={`nav-item ${active ? 'active' : ''}`}>
                <button
                  className="nav-btn"
                  onClick={() => {
                    if (item.id === 'color') onOpenColorStudio();
                    else if (item.id === 'perf') {
                      const next =
                        performance === 'eco'
                          ? 'balance'
                          : performance === 'balance'
                          ? 'ultra'
                          : 'eco';
                      onPerformanceChange(next);
                    } else {
                      onToggleFeature(item.id as keyof FeatureFlags);
                    }
                  }}
                >
                  <span className="nav-icon">{item.icon}</span>
                  {open && <span className="nav-label">{item.label}</span>}
                  {item.id === 'perf' && open && (
                    <span className="perf-badge">{performance}</span>
                  )}
                </button>

                {open && (
                  <button
                    className="help-btn"
                    onClick={() => onHelp(item.id)}
                    title="What is this?"
                  >
                    ?
                  </button>
                )}
              </div>
            );
          })}
        </nav>

        {open && (
          <div className="sidebar-footer">
            <button
              className="set-wallpaper-btn"
              onClick={onSetWallpaper}
              disabled={settingWallpaper}
            >
              {settingWallpaper ? 'Setting…' : 'Set as Wallpaper'}
            </button>
            <div className="hint">Click ? for preview & help</div>
          </div>
        )}
      </div>
    </aside>
  );
}
