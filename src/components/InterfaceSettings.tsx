import './InterfaceSettings.css';

export type InterfaceTheme = 'liquid' | 'midnight' | 'aurora' | 'neon' | 'minimal';

interface Props {
  theme: InterfaceTheme;
  lang: 'ru' | 'en';
  onSelect: (theme: InterfaceTheme) => void;
  onClose: () => void;
}

const THEMES: Array<{
  id: InterfaceTheme;
  title: string;
  subtitle: string;
  colors: [string, string, string];
}> = [
  { id: 'liquid', title: 'Liquid Glass', subtitle: 'Прозрачное жидкое стекло', colors: ['#14243c', '#70b7ff', '#d7eaff'] },
  { id: 'midnight', title: 'Midnight', subtitle: 'Строгий тёмный интерфейс', colors: ['#10151d', '#42d6c5', '#d4e5e8'] },
  { id: 'aurora', title: 'Aurora', subtitle: 'Северное сияние и мягкие градиенты', colors: ['#201637', '#a78bfa', '#6ee7d8'] },
  { id: 'neon', title: 'Neon Pulse', subtitle: 'Контрастный неоновый стиль', colors: ['#100d18', '#ff4fd8', '#80f7ff'] },
  { id: 'minimal', title: 'Minimal', subtitle: 'Минимализм без лишних эффектов', colors: ['#20242b', '#a9b5c5', '#f1f4f8'] },
];

export function InterfaceSettings({ theme, lang, onSelect, onClose }: Props) {
  const ru = lang === 'ru';
  return (
    <div className="interface-backdrop" onMouseDown={(e) => { if (e.target === e.currentTarget) onClose(); }}>
      <section className="interface-dialog" role="dialog" aria-modal="true" aria-labelledby="interface-title">
        <header className="interface-heading">
          <div>
            <span className="interface-eyebrow">{ru ? 'ПЕРСОНАЛИЗАЦИЯ' : 'PERSONALIZATION'}</span>
            <h2 id="interface-title">{ru ? 'Внешний вид' : 'Appearance'}</h2>
            <p>{ru ? 'Выбери оформление приложения' : 'Choose the look of the application'}</p>
          </div>
          <button className="interface-close" onClick={onClose} aria-label={ru ? 'Закрыть' : 'Close'}>×</button>
        </header>

        <div className="interface-grid">
          {THEMES.map((item) => (
            <button
              type="button"
              key={item.id}
              className={`interface-theme-card ${theme === item.id ? 'selected' : ''}`}
              onClick={() => onSelect(item.id)}
              aria-pressed={theme === item.id}
            >
              <div className={`interface-preview preview-${item.id}`}>
                <div className="preview-sidebar"><i /><i /><i /></div>
                <div className="preview-content">
                  <div className="preview-topline" />
                  <div className="preview-panel">
                    <span />
                    <span />
                    <span />
                  </div>
                  <div className="preview-accent" />
                </div>
              </div>
              <div className="interface-card-copy">
                <span className="interface-theme-name">{item.title}</span>
                <span className="interface-theme-subtitle">{ru ? item.subtitle : ({
                  liquid: 'Translucent liquid glass',
                  midnight: 'Clean dark interface',
                  aurora: 'Northern lights gradients',
                  neon: 'High-contrast neon look',
                  minimal: 'Simple, distraction-free UI',
                } as Record<InterfaceTheme, string>)[item.id]}</span>
              </div>
              <span className="interface-color-dots">
                {item.colors.map((color) => <i key={color} style={{ background: color }} />)}
              </span>
              {theme === item.id && <span className="interface-selected-mark">✓</span>}
            </button>
          ))}
        </div>

        <footer className="interface-footer">
          <span>{ru ? 'Изменения применяются сразу и сохраняются автоматически.' : 'Changes apply instantly and are saved automatically.'}</span>
          <button onClick={onClose}>{ru ? 'Готово' : 'Done'}</button>
        </footer>
      </section>
    </div>
  );
}
