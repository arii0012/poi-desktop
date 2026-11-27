import { useState } from 'react';
import type { FeatureFlags, PerformanceProfile } from '../types';
import type { Lang } from '../i18n';
import { t } from '../i18n';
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
  onOpenBuiltin?: () => void;
  onOpenHub?: () => void;
  onOpenInterfaceSettings?: () => void;
  onToggleLang?: () => void;
  lang?: Lang;
  autostart?: boolean;
  onToggleAutostart?: () => void;
  onCheckUpdates?: () => void;
  onImportTexture?: () => void;
}

const FEATURE_IDS = [
  'camOrbit', 'camLevitation', 'camBreathing',
  'postGlitch', 'postCrt',
  'sceneBlackhole', 'scenePlanet', 'sceneOcean', 'sceneParticles', 'scenePbr',
  'sceneLeaves', 'sceneDust', 'sceneTunnel',
  'audioReactive',
  'widgetClock', 'widgetDate', 'widgetMusic', 'widgetFps',
  'dimUnderIcons', 'autoPauseGame',
] as const;

const ICONS: Record<string, string> = {
  camOrbit: '🔄', camLevitation: '🌊', camBreathing: '💓',
  postGlitch: '📺', postCrt: '🖥️',
  sceneBlackhole: '🕳️', scenePlanet: '🌍', sceneOcean: '🌊', sceneParticles: '✨', scenePbr: '🔮',
  sceneLeaves: '🍂', sceneDust: '🌫️', sceneTunnel: '🌀',
  audioReactive: '🎵',
  widgetClock: '🕐', widgetDate: '📅', widgetMusic: '🎶', widgetFps: '⚡',
  dimUnderIcons: '🌑', autoPauseGame: '🎮',
};

export function GlassySidebar({
  features, performance, onToggleFeature, onPerformanceChange,
  onHelp, onOpenColorStudio, onSetWallpaper, settingWallpaper,
  onOpenPresets, onOpenMonitors, onOpenWeather, onOpenShader,
  onExportVideo, recording, recordProgress,
  onOpenBuiltin, onOpenHub, onOpenInterfaceSettings, onToggleLang, lang = 'en',
  autostart, onToggleAutostart, onCheckUpdates, onImportTexture,
}: Props) {
  const [open, setOpen] = useState(true);
  const [altushkaButtonVisible, setAltushkaButtonVisible] = useState(true);
  const L = (k: Parameters<typeof t>[1]) => t(lang, k);

  return (
    <aside className={`sidebar ${open ? 'open' : 'closed'}`}>
      <button className="sidebar-toggle" onClick={() => setOpen((v) => !v)}>{open ? '›' : '‹'}</button>
      <div className="sidebar-inner glass">
        <div className="sidebar-header">
          <span className="logo">CodeWall</span>
          <span className="badge">3D</span>
        </div>
        <nav className="sidebar-nav">
          {FEATURE_IDS.map((id) => (
            <div key={id} className={`nav-item ${features[id] ? 'active' : ''}`}>
              <button className="nav-btn" onClick={() => onToggleFeature(id)}>
                <span className="nav-icon">{ICONS[id] || '•'}</span>
                {open && <span className="nav-label">{id}</span>}
              </button>
              {open && <button className="help-btn" onClick={() => onHelp(id)}>?</button>}
            </div>
          ))}

          <div className="nav-item">
            <button className="nav-btn" onClick={onOpenColorStudio}>
              <span className="nav-icon">🎨</span>
              {open && <span className="nav-label">{L('colorStudio')}</span>}
            </button>
          </div>
          <div className="nav-item">
            <button className="nav-btn" onClick={onOpenBuiltin}>
              <span className="nav-icon">📚</span>
              {open && <span className="nav-label">{L('builtIn')}</span>}
            </button>
          </div>
          <div className="nav-item">
            <button className="nav-btn" onClick={onOpenHub}>
              <span className="nav-icon">⌘</span>
              {open && <span className="nav-label">{L('quickHub')}</span>}
            </button>
          </div>
          <div className="nav-item">
            <button className="nav-btn" onClick={onOpenPresets}>
              <span className="nav-icon">💾</span>
              {open && <span className="nav-label">{L('presets')}</span>}
            </button>
          </div>
          <div className="nav-item">
            <button className="nav-btn" onClick={onOpenMonitors}>
              <span className="nav-icon">🖥️</span>
              {open && <span className="nav-label">{L('monitors')}</span>}
            </button>
          </div>
          <div className="nav-item">
            <button className="nav-btn" onClick={onOpenWeather}>
              <span className="nav-icon">☁️</span>
              {open && <span className="nav-label">{L('weather')}</span>}
            </button>
          </div>
          <div className="nav-item">
            <button className="nav-btn" onClick={onOpenShader}>
              <span className="nav-icon">⚛️</span>
              {open && <span className="nav-label">{L('shader')}</span>}
            </button>
          </div>
          <div className="nav-item">
            <button className="nav-btn" onClick={() => {
              const next = performance === 'eco' ? 'balance' : performance === 'balance' ? 'ultra' : 'eco';
              onPerformanceChange(next);
            }}>
              <span className="nav-icon">⚙️</span>
              {open && <span className="nav-label">{L('performance')}</span>}
              {open && <span className="perf-badge">{performance}</span>}
            </button>
          </div>
        </nav>

        {open && (
          <div className="sidebar-footer">
            <button className="set-wallpaper-btn" onClick={onSetWallpaper}>{L('wallpaper')}</button>
            <button className="set-wallpaper-btn appearance-btn" onClick={onOpenInterfaceSettings}>
              <span>◈</span> {lang === 'ru' ? 'Внешний вид' : 'Appearance'}
            </button>
            {onExportVideo && (
              <button className="set-wallpaper-btn" style={{ marginTop: 8, background: recording ? '#333' : 'linear-gradient(135deg,#2ecc71,#27ae60)' }} onClick={onExportVideo} disabled={recording}>
                {recording ? `${Math.round((recordProgress || 0) * 100)}%` : L('exportWebm')}
              </button>
            )}
            <button className="set-wallpaper-btn" style={{ marginTop: 8, background: 'linear-gradient(135deg,#f39c12,#e67e22)' }} onClick={() => (window as any).__codewallTimelapse?.()} disabled={recording}>
              {L('timelapse')}
            </button>
            <button className="set-wallpaper-btn" style={{ marginTop: 8, background: '#2a3348' }} onClick={onImportTexture}>{L('importHdr')}</button>
            <button className="set-wallpaper-btn" style={{ marginTop: 8, background: '#2a3348' }} onClick={onToggleAutostart}>
              {L('autostart')}: {autostart ? 'ON' : 'OFF'}
            </button>
            <button className="set-wallpaper-btn" style={{ marginTop: 8, background: '#2a3348' }} onClick={onCheckUpdates}>{L('checkUpdates')}</button>
            <button className="set-wallpaper-btn" style={{ marginTop: 8, background: '#2a3348' }} onClick={onToggleLang}>
              {L('language')}: {lang.toUpperCase()}
            </button>
            {altushkaButtonVisible && (
              <button
                className="set-wallpaper-btn altushka-prank-btn"
                style={{ marginTop: 8 }}
                onClick={() => {
                  setAltushkaButtonVisible(false);
                  (window as any).codewall?.openExternal?.('https://www.google.com/search?q=%D0%94%D0%B0%D0%B9%D0%B2%D0%B8%D0%BD%D1%87%D0%B8%D0%BA');
                }}
                title={lang === 'ru' ? 'Одноразовая шуточная кнопка' : 'One-time joke button'}
              >
                💘 {lang === 'ru' ? 'Найти альтушку' : 'Find an alt girl'}
              </button>
            )}
            <div className="hint">Ctrl+H hub · Ctrl+←/→ presets</div>
          </div>
        )}
      </div>
    </aside>
  );
}
