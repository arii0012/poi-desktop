import { useCallback, useState, useEffect } from 'react';
import type { EngineState } from '../types';

const STORAGE_KEY = 'codewall_presets_v1';

export interface Preset {
  id: string;
  name: string;
  createdAt: number;
  state: EngineState;
  customShader?: string;
}

function loadAll(): Preset[] {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    return raw ? JSON.parse(raw) : [];
  } catch {
    return [];
  }
}

function saveAll(list: Preset[]) {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(list));
}

export function usePresets() {
  const [presets, setPresets] = useState<Preset[]>([]);

  useEffect(() => {
    setPresets(loadAll());
  }, []);

  const savePreset = useCallback((name: string, state: EngineState, customShader?: string) => {
    const preset: Preset = {
      id: crypto.randomUUID(),
      name: name || `Preset ${new Date().toLocaleString()}`,
      createdAt: Date.now(),
      state: structuredClone(state),
      customShader,
    };
    setPresets((prev) => {
      const next = [preset, ...prev].slice(0, 40);
      saveAll(next);
      return next;
    });
    return preset;
  }, []);

  const deletePreset = useCallback((id: string) => {
    setPresets((prev) => {
      const next = prev.filter((p) => p.id !== id);
      saveAll(next);
      return next;
    });
  }, []);

  const exportPreset = useCallback(async (preset: Preset) => {
    const json = JSON.stringify(preset, null, 2);
    const api = (window as any).codewall;
    if (api?.presetSaveDialog) {
      return api.presetSaveDialog(json);
    }
    // Browser fallback
    const blob = new Blob([json], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `${preset.name.replace(/\s+/g, '-')}.json`;
    a.click();
    URL.revokeObjectURL(url);
    return { ok: true };
  }, []);

  const importPreset = useCallback(async (): Promise<Preset | null> => {
    const api = (window as any).codewall;
    if (api?.presetOpenDialog) {
      const res = await api.presetOpenDialog();
      if (!res?.ok || !res.data) return null;
      const preset = JSON.parse(res.data) as Preset;
      if (!preset.state) return null;
      preset.id = crypto.randomUUID();
      setPresets((prev) => {
        const next = [preset, ...prev].slice(0, 40);
        saveAll(next);
        return next;
      });
      return preset;
    }
    return null;
  }, []);

  return { presets, savePreset, deletePreset, exportPreset, importPreset };
}
