import { useState, useCallback, useEffect, useMemo, useRef } from 'react';
import { SceneCanvas } from './components/SceneCanvas';
import { GlassySidebar } from './components/GlassySidebar';
import { ColorSphereStudio } from './components/ColorSphereStudio';
import { HelpDialog } from './components/HelpDialog';
import { WelcomeScreen } from './components/WelcomeScreen';
import { SuccessToast } from './components/SuccessToast';
import { OverlayWidgets } from './components/OverlayWidgets';
import { PresetPanel } from './components/PresetPanel';
import { MonitorPanel } from './components/MonitorPanel';
import { WeatherPanel } from './components/WeatherPanel';
import { ShaderEditor } from './components/ShaderEditor';
import { QuickHub } from './components/QuickHub';
import { BuiltInPresets } from './components/BuiltInPresets';
import { DimOverlay } from './components/DimOverlay';
import { WindowTitlebar } from './components/WindowTitlebar';
import { InterfaceSettings, type InterfaceTheme } from './components/InterfaceSettings';
import { useAudioReactive } from './hooks/useAudioReactive';
import { usePresets } from './hooks/usePresets';
import { useWeather, defaultWeatherSettings } from './hooks/useWeather';
import { useHotkeys } from './hooks/useHotkeys';
import { useVideoExport } from './hooks/useVideoExport';
import { usePresetSync } from './hooks/usePresetSync';
import { useNowPlaying } from './hooks/useNowPlaying';
import { useUpdates } from './hooks/useUpdates';
import { BUILTIN_PRESETS } from './presets/builtin';
import type { WeatherSettings } from './hooks/useWeather';
import type { EngineState } from './types';
import type { Lang } from './i18n';
import { t } from './i18n';

const initialState: EngineState = {
  features: {
    camOrbit: true, camLevitation: false, camBreathing: false,
    postAscii: false, postGlitch: false, postCrt: false,
    sceneBlackhole: false, sceneParticles: false, scenePbr: true,
    scenePlanet: false, sceneOcean: false, sceneLeaves: false, sceneDust: false,
    sceneTunnel: false,
    audioReactive: false, widgetClock: true, widgetDate: true, widgetMusic: true, widgetFps: false,
    autoPauseGame: true, dimUnderIcons: false,
  },
  color: { hue: 0.58, saturation: 0.85, value: 0.95, roughness: 0.32, metallic: 0.15, emission: 0, ao: 1 },
  lightDir: [0.45, 0.75, 0.4],
  performance: 'balance',
  weatherIntensity: { precip: 0.7, aurora: 0.85, wind: 0.5, rays: 0.6 },
};

type Panel = 'presets' | 'monitors' | 'weather' | 'shader' | 'hub' | 'builtin' | 'interface' | null;

const MONITOR_PRESETS_KEY = 'codewall_monitor_presets';

export default function App() {
  // Only dedicated wallpaper windows use wallpaper mode; unrelated query keys must not hide the UI.
  const wallpaperParam = typeof window !== 'undefined'
    ? new URLSearchParams(window.location.search).get('wallpaper')
    : null;
  const isWallpaper = wallpaperParam === '1' || wallpaperParam === 'true';

  const [state, setState] = useState<EngineState>(initialState);
  const [lang, setLang] = useState<Lang>(() => (localStorage.getItem('codewall_lang') as Lang) || 'ru');
  const [interfaceTheme, setInterfaceTheme] = useState<InterfaceTheme>(() => {
    const saved = localStorage.getItem('codewall_interface_theme') as InterfaceTheme | null;
    return saved && ['liquid', 'midnight', 'aurora', 'neon', 'minimal'].includes(saved) ? saved : 'liquid';
  });
  const [helpId, setHelpId] = useState<string | null>(null);
  const [showColorStudio, setShowColorStudio] = useState(!isWallpaper);
  const [showWelcome, setShowWelcome] = useState(false);
  const [toast, setToast] = useState<{ msg: string; sub?: string } | null>(null);
  const [panel, setPanel] = useState<Panel>(null);
  const [customShader, setCustomShader] = useState<string | undefined>();
  const [weatherSettings, setWeatherSettings] = useState<WeatherSettings>(defaultWeatherSettings);
  const [paused, setPaused] = useState(false);
  const [customTexture, setCustomTexture] = useState<string | null>(null);
  const [autostart, setAutostart] = useState(false);
  const presetIndexRef = useRef(0);

  const { levels, active: audioActive, error: audioError } = useAudioReactive(state.features.audioReactive && !isWallpaper);
  const { presets, savePreset, deletePreset, exportPreset, importPreset } = usePresets();
  const { data: weather, refresh: refreshWeather } = useWeather(weatherSettings);
  const { exportWebM, recording, progress } = useVideoExport();
  const { exportAllToFiles, importBundle } = usePresetSync();
  const nowPlaying = useNowPlaying(!isWallpaper);
  const updates = useUpdates();

  // Clock-based day/night soft influence when weather disabled
  const [clockIsDay, setClockIsDay] = useState(() => {
    const h = new Date().getHours();
    return h >= 6 && h < 20;
  });
  useEffect(() => {
    const id = setInterval(() => {
      const h = new Date().getHours();
      setClockIsDay(h >= 6 && h < 20);
    }, 60000);
    return () => clearInterval(id);
  }, []);

  useEffect(() => {
    if (!isWallpaper && !localStorage.getItem('codewall_welcomed')) setShowWelcome(true);
  }, [isWallpaper]);

  useEffect(() => {
    document.documentElement.dataset.theme = interfaceTheme;
    localStorage.setItem('codewall_interface_theme', interfaceTheme);
  }, [interfaceTheme]);

  useEffect(() => {
    if (audioError) setToast({ msg: 'Audio', sub: audioError });
  }, [audioError]);

  useEffect(() => {
    const api = (window as any).codewall;
    api?.getAutostart?.().then((v: boolean) => setAutostart(!!v));
    api?.onWallpaperPause?.((v: boolean) => setPaused(v));
    api?.onGameFullscreen?.((v: boolean) => {
      if (state.features.autoPauseGame) {
        setPaused(v);
        if (v) setToast({ msg: 'Auto-paused', sub: 'Fullscreen' });
      }
    });
    api?.onPowerBattery?.((onBattery: boolean) => {
      if (onBattery) {
        setState((s) => ({ ...s, performance: 'eco' }));
        setToast({ msg: t(lang, 'batteryEco') });
      } else {
        setState((s) => ({ ...s, performance: 'balance' }));
      }
    });
    api?.onSystemIdle?.(() => {
      setPaused(true);
      setToast({ msg: t(lang, 'idlePaused') });
    });
  }, [state.features.autoPauseGame, lang]);

  // Quick hub hotkey Ctrl+H
  useEffect(() => {
    const fn = (e: KeyboardEvent) => {
      if ((e.ctrlKey || e.metaKey) && e.code === 'KeyH') {
        e.preventDefault();
        setPanel((p) => (p === 'hub' ? null : 'hub'));
      }
      if (e.code === 'Escape') setPanel(null);
    };
    window.addEventListener('keydown', fn);
    return () => window.removeEventListener('keydown', fn);
  }, []);

  const update = useCallback((patch: Partial<EngineState>) => {
    setState((s) => ({ ...s, ...patch }));
  }, []);

  const toggleFeature = useCallback((key: keyof EngineState['features']) => {
    setState((s) => ({ ...s, features: { ...s.features, [key]: !s.features[key] } }));
  }, []);

  const applyBuiltin = useCallback((id: string) => {
    const p = BUILTIN_PRESETS.find((x) => x.id === id);
    if (!p) return;
    setState(p.state);
    setToast({ msg: lang === 'ru' ? p.nameRu : p.name });
  }, [lang]);

  const loadPresetByIndex = useCallback((dir: number) => {
    const all = [...BUILTIN_PRESETS.map((b) => ({ name: b.name, state: b.state })), ...presets];
    if (!all.length) return;
    presetIndexRef.current = (presetIndexRef.current + dir + all.length) % all.length;
    const p = all[presetIndexRef.current];
    setState(p.state);
    setToast({ msg: 'Preset', sub: p.name });
  }, [presets]);

  const hotkeyHandlers = useMemo(() => ({
    onNextPreset: () => loadPresetByIndex(1),
    onPrevPreset: () => loadPresetByIndex(-1),
    onTogglePause: () => {
      setPaused((v) => {
        const next = !v;
        (window as any).codewall?.wallpaperPause?.(null, next);
        setToast({ msg: next ? 'Paused' : 'Resumed' });
        return next;
      });
    },
    onToggleAudio: () => toggleFeature('audioReactive'),
    onSavePreset: () => {
      const p = savePreset(`Quick ${new Date().toLocaleTimeString()}`, state, customShader);
      setToast({ msg: 'Saved', sub: p.name });
    },
    onExportVideo: async () => {
      try {
        setToast({ msg: 'Recording…' });
        await exportWebM(5, 'normal');
        setToast({ msg: 'WebM saved' });
      } catch { setToast({ msg: 'Export failed' }); }
    },
  }), [loadPresetByIndex, toggleFeature, savePreset, state, customShader, exportWebM]);

  useHotkeys(hotkeyHandlers, !isWallpaper);

  useEffect(() => {
    (window as any).__codewallTimelapse = async () => {
      try {
        setToast({ msg: 'Timelapse 20s…' });
        sessionStorage.setItem('codewall_timelapse', '1');
        await exportWebM(20, 'timelapse');
        sessionStorage.removeItem('codewall_timelapse');
        setToast({ msg: 'Timelapse saved' });
      } catch {
        sessionStorage.removeItem('codewall_timelapse');
        setToast({ msg: 'Failed' });
      }
    };
  }, [exportWebM]);

  const effectiveWeather = weatherSettings.enabled
    ? weather
    : { temp: 0, weatherCode: clockIsDay ? 0 : 1, isDay: clockIsDay, wind: 0, humidity: 50, description: clockIsDay ? 'Day' : 'Night' };

  // Keep the studio mounted while the first-run welcome card is shown.
  // Hiding the entire UI here caused the app to appear briefly and then vanish.
  const showUI = !isWallpaper;

  return (
    <div className="app-root" style={{ width: '100%', height: '100%', position: 'relative' }}>
      {!isWallpaper && <WindowTitlebar />}
      {!paused && (
        <SceneCanvas
          state={state}
          audio={levels}
          weather={effectiveWeather}
          customShader={customShader}
        />
      )}
      {paused && (
        <div style={{ position: 'absolute', inset: 0, zIndex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center', background: '#06080f', color: '#8a9bb8' }}>
          Paused
        </div>
      )}

      {state.features.dimUnderIcons && <DimOverlay enabled />}

      {showUI && (
        <OverlayWidgets
          showClock={state.features.widgetClock}
          showDate={state.features.widgetDate}
          showMusic={state.features.widgetMusic}
          showFps={state.features.widgetFps}
          audio={levels}
          audioActive={audioActive}
          nowPlaying={nowPlaying}
        />
      )}

      {showColorStudio && showUI && (
        <ColorSphereStudio
          color={state.color}
          lightDir={state.lightDir}
          onColorChange={(color) => update({ color })}
          onLightDirChange={(lightDir) => update({ lightDir })}
        />
      )}

      {showUI && (
        <GlassySidebar
          features={state.features}
          performance={state.performance}
          onToggleFeature={toggleFeature}
          onPerformanceChange={(p) => update({ performance: p })}
          onHelp={(id) => setHelpId(id)}
          onOpenColorStudio={() => setShowColorStudio((v) => !v)}
          onSetWallpaper={() => setPanel('monitors')}
          settingWallpaper={false}
          onOpenPresets={() => setPanel('presets')}
          onOpenMonitors={() => setPanel('monitors')}
          onOpenWeather={() => setPanel('weather')}
          onOpenShader={() => setPanel('shader')}
          onExportVideo={hotkeyHandlers.onExportVideo}
          recording={recording}
          recordProgress={progress}
          onOpenBuiltin={() => setPanel('builtin')}
          onOpenHub={() => setPanel('hub')}
          onOpenInterfaceSettings={() => setPanel('interface')}
          onToggleLang={() => {
            const next = lang === 'ru' ? 'en' : 'ru';
            setLang(next);
            localStorage.setItem('codewall_lang', next);
          }}
          lang={lang}
          autostart={autostart}
          onToggleAutostart={async () => {
            const next = !autostart;
            await (window as any).codewall?.setAutostart?.(next);
            setAutostart(next);
            setToast({ msg: t(lang, 'autostart'), sub: next ? 'ON' : 'OFF' });
          }}
          onCheckUpdates={async () => {
            await updates.check();
            if (updates.status === 'update') setToast({ msg: t(lang, 'updateAvailable'), sub: updates.latest || '' });
            else if (updates.status === 'latest') setToast({ msg: t(lang, 'upToDate') });
            else setToast({ msg: t(lang, 'checkUpdates'), sub: '…' });
          }}
          onImportTexture={async () => {
            const res = await (window as any).codewall?.openTextureDialog?.();
            if (res?.ok) {
              setCustomTexture(res.dataUrl);
              setToast({ msg: t(lang, 'importHdr'), sub: 'OK' });
            }
          }}
        />
      )}

      {helpId && <HelpDialog featureId={helpId} onClose={() => setHelpId(null)} />}
      {showWelcome && <WelcomeScreen onFinish={() => setShowWelcome(false)} />}
      {toast && <SuccessToast message={toast.msg} sub={toast.sub} onDone={() => setToast(null)} />}

      {panel === 'hub' && <QuickHub lang={lang} onPick={applyBuiltin} onClose={() => setPanel(null)} />}
      {panel === 'interface' && (
        <InterfaceSettings
          theme={interfaceTheme}
          lang={lang}
          onSelect={setInterfaceTheme}
          onClose={() => setPanel(null)}
        />
      )}
      {panel === 'builtin' && <BuiltInPresets lang={lang} onPick={applyBuiltin} onClose={() => setPanel(null)} />}

      {panel === 'presets' && (
        <PresetPanel
          presets={presets}
          currentState={state}
          customShader={customShader}
          onSave={(name) => { savePreset(name, state, customShader); setToast({ msg: 'Saved', sub: name }); }}
          onLoad={(p) => { setState(p.state); if (p.customShader) setCustomShader(p.customShader); setPanel(null); }}
          onDelete={deletePreset}
          onExport={(p) => exportPreset(p)}
          onImport={async () => { const p = await importPreset(); if (p) setToast({ msg: 'Imported', sub: p.name }); }}
          onClose={() => setPanel(null)}
          onExportAll={async () => { await exportAllToFiles(presets); setToast({ msg: 'Bundle exported' }); }}
          onImportBundle={async () => {
            const list = await importBundle();
            for (const pr of list) savePreset(pr.name, pr.state, pr.customShader);
            setToast({ msg: 'Bundle', sub: `${list.length}` });
          }}
        />
      )}

      {panel === 'monitors' && (
        <MonitorPanel state={state} onClose={() => setPanel(null)} onToast={(msg, sub) => setToast({ msg, sub })} />
      )}

      {panel === 'weather' && (
        <WeatherPanel
          settings={weatherSettings}
          data={weather}
          onChange={setWeatherSettings}
          onClose={() => setPanel(null)}
          onRefresh={refreshWeather}
          intensity={state.weatherIntensity}
          onIntensity={(weatherIntensity) => update({ weatherIntensity })}
        />
      )}

      {panel === 'shader' && (
        <ShaderEditor
          initialCode={customShader}
          onApply={(code) => { setCustomShader(code); setToast({ msg: 'Shader applied' }); setPanel(null); }}
          onClose={() => setPanel(null)}
        />
      )}
    </div>
  );
}
