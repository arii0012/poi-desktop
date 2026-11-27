import { BUILTIN_PRESETS } from '../presets/builtin';
import type { Lang } from '../i18n';
import { t } from '../i18n';
import './Panel.css';

interface Props {
  lang: Lang;
  onPick: (id: string) => void;
  onClose: () => void;
}

export function QuickHub({ lang, onPick, onClose }: Props) {
  return (
    <div className="panel-overlay" onClick={onClose}>
      <div className="panel glass wide" onClick={(e) => e.stopPropagation()}>
        <div className="panel-header">
          <h2>{t(lang, 'quickHub')}</h2>
          <button className="panel-x" onClick={onClose}>×</button>
        </div>
        <div className="panel-label">{t(lang, 'builtIn')}</div>
        <div className="monitor-grid">
          {BUILTIN_PRESETS.map((p) => (
            <button
              key={p.id}
              className="monitor-card"
              onClick={() => {
                onPick(p.id);
                onClose();
              }}
            >
              <div className="monitor-title">
                <span style={{ fontSize: 20 }}>{p.emoji}</span>
                {lang === 'ru' ? p.nameRu : p.name}
              </div>
            </button>
          ))}
        </div>
        <div className="hint" style={{ marginTop: 12, textAlign: 'center', color: 'var(--text-dim)', fontSize: 12 }}>
          Win+` or Ctrl+H · Esc to close
        </div>
      </div>
    </div>
  );
}
