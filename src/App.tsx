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
import { DimOverlay } from './components/DimOverlay';
import { useAudioReactive } from './hooks/useAudioReactive';
import { usePresets } from './hooks/usePresets';
import { useWeather, defaultWeatherSettings } from './hooks/useWeather';
import { useHotkeys } from './hooks/useHotkeys';
import { useVideoExport } from './hooks/useVideoExport';
import { usePresetSync } from './hooks/usePresetSync';
import type { WeatherSettings } from './hooks/useWeather';
import type { EngineState } from './types';

const initialState: EngineState = {
  features: {
    camOrbit: true,
    camLevitation: false,
    camBreathing: false,
    postAscii: false,
    postGlitch: false,
    postCrt: false,
    sceneBlackhole: false,
    sceneParticles: false,
    scenePbr: true,
    scenePlanet: false,
    sceneOcean: false,
    audioReactive: false,
    widgetClock: true,
    widgetDate: true,
    widgetMusic: true,
    widgetFps: false,
    sceneLeaves: false,
  },
  color: {
    hue: 0.58, saturation: 0.85, value: 0.95,
    roughness: 0.32, metallic: 0.15, emission: 0.0, ao: 1.0,
  },
  lightDir: [0.45, 0.75, 0.4],
  performance: 'balance',
  weatherIntensity: { precip: 0.7, aurora: 0.85, wind: 0.5, rays: 0.6 },
};

type Panel = 'presets' | 'monitors' | 'weather' | 'shader' | null;

export default function App() {
  const isWallpaper = typeof window !== 'undefined' &&
    new URLSearchParams(window.location.search).has('wallpaper');

  const [state, setState] = useState<EngineState>(initialState);
  const [helpId, setHelpId] = useState<string | null>(null);
  const [showColorStudio, setShowColorStudio] = useState(!isWallpaper);
  const [showWelcome, setShowWelcome] = useState(false);
  const [toast, setToast] = useState<{ msg: string; sub?: string } | null>(null);
  const [panel, setPanel] = useState<Panel>(null);
  const [customShader, setCustomShader] = useState<string | undefined>();
  const [weatherSettings, setWeatherSettings] = useState<WeatherSettings>(defaultWeatherSettings);
  const [paused, setPaused] = useState(false);
  const presetIndexRef = useRef(0);

  const { levels, active: audioActive, error: audioError } = useAudioReactive(
    state.features.audioReactive && !isWallpaper
  );
  const { presets, savePreset, deletePreset, exportPreset, importPreset } = usePresets();
  const { data: weather, refresh: refreshWeather } = useWeather(weatherSettings);
  const { exportWebM, recording, progress } = useVideoExport();
  const { exportAllToFiles, importBundle } = usePresetSync();

  useEffect(() => {
    if (!isWallpaper && !localStorage.getItem('codewall_welcomed')) setShowWelcome(true);
  }, [isWallpaper]);

  useEffect(() => {
    if (audioError) setToast({ msg: 'Audio', sub: audioError });
  }, [audioError]);

  // Pause from main process (live wallpaper)
  useEffect(() => {
    const api = (window as any).codewall;
    api?.onWallpaperPause?.((v: boolean) => setPaused(v));
    api?.onGameFullscreen?.((v: boolean) => {
      if (state.features.autoPauseGame) {
        setPaused(v);
        if (v) setToast({ msg: 'Auto-paused', sub: 'Fullscreen app detected' });
      }
    });
  }, [state.features.autoPauseGame]);

  const update = useCallback((patch: Partial<EngineState>) => {
    setState((s) => ({ ...s, ...patch }));
  }, []);

  const toggleFeature = useCallback((key: keyof EngineState['features']) => {
    setState((s) => ({
      ...s,
      features: { ...s.features, [key]: !s.features[key] },
    }));
  }, []);

  const loadPresetByIndex = useCallback((dir: number) => {
    if (presets.length === 0) {
      setToast({ msg: 'No presets', sub: 'Save one first' });
      return;
    }
    presetIndexRef.current =
      (presetIndexRef.current + dir + presets.length) % presets.length;
    const p = presets[presetIndexRef.current];
    setState(p.state);
    if (p.customShader) setCustomShader(p.customShader);
    setToast({ msg: 'Preset', sub: p.name });
  }, [presets]);

  const hotkeyHandlers = useMemo(() => ({
    onNextPreset: () => loadPresetByIndex(1),
    onPrevPreset: () => loadPresetByIndex(-1),
    onTogglePause: () => {
      setPaused((v) => {
        const next = !v;
        const api = (window as any).codewall;
        api?.wallpaperPause?.(null, next);
        setToast({ msg: next ? 'Paused' : 'Resumed' });
        return next;
      });
    },
    onToggleAudio: () => toggleFeature('audioReactive'),
    onSavePreset: () => {
      const p = savePreset(`Quick ${new Date().toLocaleTimeString()}`, state, customShader);
      setToast({ msg: 'Preset saved', sub: p.name });
    },
    onExportVideo: async () => {
      try {
        setToast({ msg: 'Recording…', sub: '5 seconds' });
        await exportWebM(5, 'normal');
        setToast({ msg: 'Video exported', sub: 'WebM downloaded' });
      } catch {
        setToast({ msg: 'Export failed' });
      }
    },
  }), [loadPresetByIndex, toggleFeature, savePreset, state, customShader, exportWebM]);

  useHotkeys(hotkeyHandlers, !isWallpaper);

  useEffect(() => {
    (window as any).__codewallTimelapse = async () => {
      try {
        setToast({ msg: 'Timelapse…', sub: '20s, camera sped up' });
        // Flag for SceneCanvas via sessionStorage
        sessionStorage.setItem('codewall_timelapse', '1');
        await exportWebM(20, 'timelapse');
        sessionStorage.removeItem('codewall_timelapse');
        setToast({ msg: 'Timelapse saved', sub: 'WebM downloaded' });
      } catch {
        sessionStorage.removeItem('codewall_timelapse');
        setToast({ msg: 'Timelapse failed' });
      }
    };
    return () => { delete (window as any).__codewallTimelapse; };
  }, [exportWebM]);

  const showUI = !isWallpaper && !showWelcome;

  return (
    <div style={{ width: '100%', height: '100%', position: 'relative' }}>
      {!paused && (
        <>
        <SceneCanvas
          state={state}
          audio={levels}
          weather={weatherSettings.enabled ? weather : null}
          customShader={customShader}
        />
      )}
      {paused && (
        <div style={{
          position: 'absolute', inset: 0, zIndex: 1,
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          background: '#06080f', color: '#8a9bb8', fontSize: 14,
        }}>
          Paused — Ctrl+Space to resume
        </div>
      )}

      {(isWallpaper ? state.features.dimUnderIcons : state.features.dimUnderIcons) && (
        <DimOverlay enabled />
      )}

      {showUI && (
        <OverlayWidgets
          showClock={state.features.widgetClock}
          showDate={state.features.widgetDate}
          showMusic={state.features.widgetMusic}
          showFps={state.features.widgetFps}
          audio={levels}
          audioActive={audioActive}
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
        />
      )}

      {helpId && <HelpDialog featureId={helpId} onClose={() => setHelpId(null)} />}
      {showWelcome && <WelcomeScreen onFinish={() => setShowWelcome(false)} />}
      {toast && (
        <SuccessToast message={toast.msg} sub={toast.sub} onDone={() => setToast(null)} />
      )}

      {panel === 'presets' && (
        <PresetPanel
          presets={presets}
          currentState={state}
          customShader={customShader}
          onSave={(name) => {
            savePreset(name, state, customShader);
            setToast({ msg: 'Preset saved', sub: name || 'Untitled' });
          }}
          onLoad={(p) => {
            setState(p.state);
            if (p.customShader) setCustomShader(p.customShader);
            setToast({ msg: 'Preset loaded', sub: p.name });
            setPanel(null);
          }}
          onDelete={deletePreset}
          onExport={(p) => exportPreset(p)}
          onImport={async () => {
            const p = await importPreset();
            if (p) setToast({ msg: 'Imported', sub: p.name });
          }}
          onClose={() => setPanel(null)}
          onExportAll={async () => {
            await exportAllToFiles(presets);
            setToast({ msg: 'Bundle exported', sub: 'Save to cloud folder to sync PCs' });
          }}
          onImportBundle={async () => {
            const list = await importBundle();
            for (const pr of list) savePreset(pr.name, pr.state, pr.customShader);
            setToast({ msg: 'Bundle imported', sub: `${list.length} presets` });
          }}
        />
      )}

      {panel === 'monitors' && (
        <MonitorPanel
          state={state}
          onClose={() => setPanel(null)}
          onToast={(msg, sub) => setToast({ msg, sub })}
        />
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
          onApply={(code) => {
            setCustomShader(code);
            setToast({ msg: 'Custom shader applied' });
            setPanel(null);
          }}
          onClose={() => setPanel(null)}
        />
      )}
    </div>
  );
}
