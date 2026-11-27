import { useCallback } from 'react';
import type { Preset } from './usePresets';

const SYNC_FOLDER_KEY = 'codewall_sync_folder_hint';

/**
 * File-based preset sync between PCs:
 * - Export all presets to a folder (e.g. Dropbox/OneDrive/Google Drive)
 * - Import all JSON from that folder
 *
 * True cloud would need backend; this uses shared-folder workflow.
 */
export function usePresetSync() {
  const exportAllToFiles = useCallback(async (presets: Preset[]) => {
    const api = (window as any).codewall;
    if (!api?.presetSaveDialog) {
      // sequential browser downloads
      for (const p of presets) {
        const blob = new Blob([JSON.stringify(p, null, 2)], {
          type: 'application/json',
        });
        const url = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = `codewall-${p.name.replace(/\s+/g, '-')}.json`;
        a.click();
        URL.revokeObjectURL(url);
      }
      return { ok: true, count: presets.length };
    }

    // Save a bundle file
    const bundle = {
      version: 1,
      exportedAt: Date.now(),
      presets,
    };
    const res = await api.presetSaveDialog(JSON.stringify(bundle, null, 2));
    if (res?.path) {
      localStorage.setItem(SYNC_FOLDER_KEY, res.path);
    }
    return res;
  }, []);

  const importBundle = useCallback(async (): Promise<Preset[]> => {
    const api = (window as any).codewall;
    if (!api?.presetOpenDialog) return [];
    const res = await api.presetOpenDialog();
    if (!res?.ok || !res.data) return [];

    const parsed = JSON.parse(res.data);
    if (Array.isArray(parsed.presets)) {
      return parsed.presets as Preset[];
    }
    // single preset file
    if (parsed.state) return [parsed as Preset];
    return [];
  }, []);

  return { exportAllToFiles, importBundle };
}
