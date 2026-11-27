import type { WeatherSettings } from '../hooks/useWeather';
import type { WeatherData } from '../hooks/useWeather';
import './Panel.css';

interface Props {
  settings: WeatherSettings;
  data: WeatherData | null;
  onChange: (s: WeatherSettings) => void;
  onClose: () => void;
  onRefresh: () => void;
}

export function WeatherPanel({ settings, data, onChange, onClose, onRefresh }: Props) {
  return (
    <div className="panel-overlay" onClick={onClose}>
      <div className="panel glass" onClick={(e) => e.stopPropagation()}>
        <div className="panel-header">
          <h2>Weather & Day/Night</h2>
          <button className="panel-x" onClick={onClose}>×</button>
        </div>

        <label className="toggle-row">
          <span>Enable weather lighting</span>
          <input
            type="checkbox"
            checked={settings.enabled}
            onChange={(e) => onChange({ ...settings, enabled: e.target.checked })}
          />
        </label>

        <label className="toggle-row">
          <span>Use device location</span>
          <input
            type="checkbox"
            checked={settings.useGeo}
            onChange={(e) => onChange({ ...settings, useGeo: e.target.checked })}
          />
        </label>

        {!settings.useGeo && (
          <div className="panel-row">
            <input
              className="panel-input"
              type="number"
              step="0.01"
              value={settings.lat}
              onChange={(e) => onChange({ ...settings, lat: Number(e.target.value) })}
              placeholder="Latitude"

            />
            <input
              className="panel-input"
              type="number"
              step="0.01"
              value={settings.lon}
              onChange={(e) => onChange({ ...settings, lon: Number(e.target.value) })}
              placeholder="Longitude"
            />
          </div>
        )}

        <div className="panel-section">
          <label className="panel-label">Day / Night override</label>
          <div className="panel-row">
            {([null, false, true] as const).map((v) => (
              <button
                key={String(v)}
                className={`chip ${settings.manualNight === v ? 'on' : ''}`}
                onClick={() => onChange({ ...settings, manualNight: v })}
              >
                {v === null ? 'Auto' : v ? 'Force Night' : 'Force Day'}
              </button>
            ))}
          </div>
        </div>

        {data && (
          <div className="weather-card">
            <div className="weather-temp">{Math.round(data.temp)}°</div>
            <div className="weather-desc">
              {data.description} · {data.isDay ? 'Day' : 'Night'}
            </div>
            <div className="weather-meta">
              Wind {data.wind} · Humidity {data.humidity}%
            </div>
          </div>
        )}

        <button className="btn-primary sm" onClick={onRefresh} style={{ marginTop: 12 }}>
          Refresh weather
        </button>
      </div>
    </div>
  );
}
