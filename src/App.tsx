import { useState, useCallback, useEffect } from 'react';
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
import { useAudioReactive } from './hooks/useAudioReactive';
import { usePresets } from './hooks/usePresets';
import { useWeather, defaultWeatherSettings } from './hooks/useWeather';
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
  },
  color: {
    hue: 0.58,
    saturation: 0.85,
    value: 0.95,
    roughness: 0.32,
    metallic: 0.15,
    emission: 0.0,
    ao: 1.0,
  },
  lightDir: [0.45, 0.75, 0.4],
  performance: 'balance',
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
  const [settingWallpaper, setSettingWallpaper] = useState(false);
  const [panel, setPanel] = useState<Panel>(null);
  const [customShader, setCustomShader] = useState<string | undefined>();
  const [weatherSettings, setWeatherSettings] = useState<WeatherSettings>(defaultWeatherSettings);

  const { levels, active: audioActive, error: audioError } = useAudioReactive(
    state.features.audioReactive && !isWallpaper
  );
  const { presets, savePreset, deletePreset, exportPreset, importPreset } = usePresets();
  const { data: weather, refresh: refreshWeather } = useWeather(weatherSettings);

  useEffect(() => {
    if (!isWallpaper && !localStorage.getItem('codewall_welcomed')) {
      setShowWelcome(true);
    }
  }, [isWallpaper]);

  useEffect(() => {
    if (audioError) setToast({ msg: 'Audio', sub: audioError });
  }, [audioError]);

  const update = useCallback((patch: Partial<EngineState>) => {
    setState((s) => ({ ...s, ...patch }));
  }, []);

  const toggleFeature = useCallback((key: keyof EngineState['features']) => {
    setState((s) => ({
      ...s,
      features: { ...s.features, [key]: !s.features[key] },
    }));
  }, []);

  const handleSetWallpaper = async () => {
    setPanel('monitors');
  };

  const showUI = !isWallpaper && !showWelcome;

  return (
    <div style={{ width: '100%', height: '100%', position: 'relative' }}>
      <SceneCanvas
        state={state}
        audio={levels}
        weather={weatherSettings.enabled ? weather : null}
        customShader={customShader}
      />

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
          onSetWallpaper={handleSetWallpaper}
          settingWallpaper={settingWallpaper}
          onOpenPresets={() => setPanel('presets')}
          onOpenMonitors={() => setPanel('monitors')}
          onOpenWeather={() => setPanel('weather')}
          onOpenShader={() => setPanel('shader')}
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
            if (p) setToast({ msg: 'Preset imported', sub: p.name });
          }}
          onClose={() => setPanel(null)}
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
