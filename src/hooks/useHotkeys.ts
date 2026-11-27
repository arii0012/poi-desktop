import { useEffect } from 'react';

export interface HotkeyHandlers {
  onNextPreset?: () => void;
  onPrevPreset?: () => void;
  onTogglePause?: () => void;
  onToggleAudio?: () => void;
  onSavePreset?: () => void;
  onExportVideo?: () => void;
}

/**
 * Global hotkeys:
 * Ctrl+Right / Ctrl+Left — next / prev preset
 * Ctrl+Space — pause / resume live wallpaper animation
 * Ctrl+Shift+A — toggle audio reactive
 * Ctrl+S — quick save preset
 * Ctrl+Shift+E — export WebM
 */
export function useHotkeys(handlers: HotkeyHandlers, enabled = true) {
  useEffect(() => {
    if (!enabled) return;

    const onKey = (e: KeyboardEvent) => {
      const ctrl = e.ctrlKey || e.metaKey;
      if (!ctrl) return;

      if (e.code === 'ArrowRight' && handlers.onNextPreset) {
        e.preventDefault();
        handlers.onNextPreset();
      } else if (e.code === 'ArrowLeft' && handlers.onPrevPreset) {
        e.preventDefault();
        handlers.onPrevPreset();
      } else if (e.code === 'Space' && handlers.onTogglePause) {
        e.preventDefault();
        handlers.onTogglePause();
      } else if (e.shiftKey && e.code === 'KeyA' && handlers.onToggleAudio) {
        e.preventDefault();
        handlers.onToggleAudio();
      } else if (e.code === 'KeyS' && !e.shiftKey && handlers.onSavePreset) {
        e.preventDefault();
        handlers.onSavePreset();
      } else if (e.shiftKey && e.code === 'KeyE' && handlers.onExportVideo) {
        e.preventDefault();
        handlers.onExportVideo();
      }
    };

    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [handlers, enabled]);
}
