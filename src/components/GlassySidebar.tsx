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
  onOpenPresets: () => void;
  onOpenMonitors: () => void;
  onOpenWeather: () => void;
  onOpenShader: () => void;
  onExportVideo?: () => void;
  recording?: boolean;
  recordProgress?: number;
}

const ITEMS: { id: string; label: string; icon: string; kind?: 'feature' | 'action' }[] = [
  { id: 'camOrbit', label: 'Orbit', icon: '🔄' },
  { id: 'camLevitation', label: 'Float', icon: '🌊' },
  { id: 'camBreathing', label: 'Pulse', icon: '💓' },
  { id: 'postGlitch', label: 'Glitch', icon: '📺' },
  { id: 'postCrt', label: 'CRT', icon: '🖥️' },
  { id: 'sceneBlackhole', label: 'Black Hole', icon: '🕳️' },
  { id: 'scenePlanet', label: 'Planet', icon: '🌍' },
  { id: 'sceneOcean', label: 'Ocean', icon: '🌊' },
  { id: 'sceneParticles', label: 'Particles', icon: '✨' },
  { id: 'sceneLeaves', label: 'Leaves', icon: '🍂' },
  { id: 'sceneDust', label: 'Dust', icon: '🌫️' },
  { id: 'dimUnderIcons', label: 'Dim icons', icon: '🌑' },
  { id: 'autoPauseGame', label: 'Auto-pause', icon: '🎮' },
  { id: 'scenePbr', label: 'PBR Sphere', icon: '🔮' },
  { id: 'audioReactive', label: 'Audio React', icon: '🎵' },
  { id: 'widgetClock', label: 'Clock', icon: '🕐' },
  { id: 'widgetDate', label: 'Date', icon: '📅' },
  { id: 'widgetMusic', label: 'Music Bars', icon: '🎶' },
  { id: 'widgetFps', label: 'FPS', icon: '⚡' },
  { id: 'color', label: 'Color Studio', icon: '🎨', kind: 'action' },
  { id: 'presets', label: 'Presets', icon: '💾', kind: 'action' },
  { id: 'monitors', label: 'Monitors', icon: '🖥️', kind: 'action' },
  { id: 'weather', label: 'Weather', icon: '☁️', kind: 'action' },
  { id: 'shader', label: 'Shader Editor', icon: '⚛️', kind: 'action' },
  { id: 'perf', label: 'Performance', icon: '⚙️', kind: 'action' },
];

export function GlassySidebar({
  features, performance, onToggleFeature, onPerformanceChange,
  onHelp, onOpenColorStudio, onSetWallpaper, settingWallpaper,
  onOpenPresets, onOpenMonitors, onOpenWeather, onOpenShader,
  onExportVideo, recording, recordProgress,
}: Props) {
  const [open, setOpen] = useState(true);

  return (
    <aside className={`sidebar ${open ? 'open' : 'closed'}`}>
      <button className="sidebar-toggle" onClick={() => setOpen((v) => !v)}>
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
            const active = isFeature ? features[item.id as keyof FeatureFlags] : false;
            return (
              <div key={item.id} className={`nav-item ${active ? 'active' : ''}`}>
                <button
                  className="nav-btn"
                  onClick={() => {
                    if (item.id === 'color') onOpenColorStudio();
                    else if (item.id === 'presets') onOpenPresets();
                    else if (item.id === 'monitors') onOpenMonitors();
                    else if (item.id === 'weather') onOpenWeather();
                    else if (item.id === 'shader') onOpenShader();
                    else if (item.id === 'perf') {
                      const next = performance === 'eco' ? 'balance' : performance === 'balance' ? 'ultra' : 'eco';
                      onPerformanceChange(next);
                    } else if (isFeature) onToggleFeature(item.id as keyof FeatureFlags);
                  }}
                >
                  <span className="nav-icon">{item.icon}</span>
                  {open && <span className="nav-label">{item.label}</span>}
                  {item.id === 'perf' && open && <span className="perf-badge">{performance}</span>}
                </button>
                {open && isFeature && (
                  <button className="help-btn" onClick={() => onHelp(item.id)}>?</button>
                )}
              </div>
            );
          })}
        </nav>
        {open && (
          <div className="sidebar-footer">
            <button className="set-wallpaper-btn" onClick={onSetWallpaper} disabled={settingWallpaper}>
              Wallpaper / Monitors
            </button>
            {onExportVideo && (
              <button
                className="set-wallpaper-btn"
                style={{ marginTop: 8, background: recording ? '#333' : 'linear-gradient(135deg,#2ecc71,#27ae60)' }}
                onClick={onExportVideo}
                disabled={recording}
              >
                {recording ? `Recording ${Math.round((recordProgress || 0) * 100)}%` : 'Export WebM (5s)'}
              </button>
            )}
            {onExportVideo && (
              <button
                className="set-wallpaper-btn"
                style={{ marginTop: 8, background: recording ? '#333' : 'linear-gradient(135deg,#f39c12,#e67e22)' }}
                onClick={() => (window as any).__codewallTimelapse?.()}
                disabled={recording}
              >
                Timelapse 20s
              </button>
            )}
            <div className="hint">Ctrl+←/→ presets · Ctrl+Space pause · Ctrl+Shift+E video</div>
          </div>
        )}
      </div>
    </aside>
  );
}
