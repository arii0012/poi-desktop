import { useState } from 'react';
import type { EngineState } from '../types';
import type { Preset } from '../hooks/usePresets';
import './Panel.css';

interface Props {
  presets: Preset[];
  currentState: EngineState;
  customShader?: string;
  onSave: (name: string) => void;
  onLoad: (preset: Preset) => void;
  onDelete: (id: string) => void;
  onExport: (preset: Preset) => void;
  onImport: () => void;
  onClose: () => void;
  onExportAll?: () => void;
  onImportBundle?: () => void;
}

export function PresetPanel({
  presets,
  onSave,
  onLoad,
  onDelete,
  onExport,
  onImport,
  onClose,
  onExportAll,
  onImportBundle,
}: Props) {
  const [name, setName] = useState('');

  return (
    <div className="panel-overlay" onClick={onClose}>
      <div className="panel glass" onClick={(e) => e.stopPropagation()}>
        <div className="panel-header">
          <h2>Presets</h2>
          <button className="panel-x" onClick={onClose}>×</button>
        </div>

        <div className="panel-row">
          <input
            className="panel-input"
            placeholder="Preset name…"
            value={name}
            onChange={(e) => setName(e.target.value)}
          />
          <button className="btn-primary sm" onClick={() => { onSave(name); setName(''); }}>
            Save current
          </button>
        </div>

        <div className="panel-row">
          <button className="btn-ghost sm" onClick={onImport}>Import JSON</button>
          {onImportBundle && (
            <button className="btn-ghost sm" onClick={onImportBundle}>Import bundle</button>
          )}
          {onExportAll && (
            <button className="btn-ghost sm" onClick={onExportAll}>Export all (sync)</button>
          )}
        </div>

        <div className="preset-list">
          {presets.length === 0 && (
            <div className="panel-empty">No saved presets yet</div>
          )}
          {presets.map((p) => (
            <div key={p.id} className="preset-item">
              <div className="preset-info">
                <div className="preset-name">{p.name}</div>
                <div className="preset-meta">
                  {new Date(p.createdAt).toLocaleString()}
                </div>
              </div>
              <div className="preset-actions">
                <button onClick={() => onLoad(p)} title="Load">Load</button>
                <button onClick={() => onExport(p)} title="Export">Share</button>
                <button className="danger" onClick={() => onDelete(p.id)} title="Delete">✕</button>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
