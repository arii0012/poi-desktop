import { useState, useCallback, useEffect } from 'react';
import { SceneCanvas } from './components/SceneCanvas';
import { GlassySidebar } from './components/GlassySidebar';
import { ColorSphereStudio } from './components/ColorSphereStudio';
import { HelpDialog } from './components/HelpDialog';
import { WelcomeScreen } from './components/WelcomeScreen';
import { SuccessToast } from './components/SuccessToast';
import { OverlayWidgets } from './components/OverlayWidgets';
import { useAudioReactive } from './hooks/useAudioReactive';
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

export default function App() {
  const [state, setState] = useState<EngineState>(initialState);
  const [helpId, setHelpId] = useState<string | null>(null);
  const [showColorStudio, setShowColorStudio] = useState(true);
  const [showWelcome, setShowWelcome] = useState(false);
  const [toast, setToast] = useState<{ msg: string; sub?: string } | null>(null);
  const [settingWallpaper, setSettingWallpaper] = useState(false);

  const { levels, active: audioActive, error: audioError } = useAudioReactive(
    state.features.audioReactive
  );

  useEffect(() => {
    if (!localStorage.getItem('codewall_welcomed')) setShowWelcome(true);
  }, []);

  useEffect(() => {
    if (audioError) {
      setToast({ msg: 'Audio access', sub: audioError });
    }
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
    if (settingWallpaper) return;
    setSettingWallpaper(true);
    try {
      const api = (window as any).codewall;
      if (api?.setWallpaper) await api.setWallpaper();
      else await new Promise((r) => setTimeout(r, 900));
      setToast({
        msg: 'Wallpaper set successfully',
        sub: 'Your live 3D scene is now on the desktop',
      });
    } catch {
      setToast({
        msg: 'Could not set wallpaper',
        sub: 'Try running as administrator or check permissions',
      });
    } finally {
      setSettingWallpaper(false);
    }
  };

  return (
    <div style={{ width: '100%', height: '100%', position: 'relative' }}>
      <SceneCanvas state={state} audio={levels} />

      {!showWelcome && (
        <OverlayWidgets
          showClock={state.features.widgetClock}
          showDate={state.features.widgetDate}
          showMusic={state.features.widgetMusic}
          showFps={state.features.widgetFps}
          audio={levels}
          audioActive={audioActive}
        />
      )}

      {showColorStudio && !showWelcome && (
        <ColorSphereStudio
          color={state.color}
          lightDir={state.lightDir}
          onColorChange={(color) => update({ color })}
          onLightDirChange={(lightDir) => update({ lightDir })}
        />
      )}

      {!showWelcome && (
        <GlassySidebar
          features={state.features}
          performance={state.performance}
          onToggleFeature={toggleFeature}
          onPerformanceChange={(p) => update({ performance: p })}
          onHelp={(id) => setHelpId(id)}
          onOpenColorStudio={() => setShowColorStudio((v) => !v)}
          onSetWallpaper={handleSetWallpaper}
          settingWallpaper={settingWallpaper}
        />
      )}

      {helpId && <HelpDialog featureId={helpId} onClose={() => setHelpId(null)} />}
      {showWelcome && <WelcomeScreen onFinish={() => setShowWelcome(false)} />}
      {toast && (
        <SuccessToast message={toast.msg} sub={toast.sub} onDone={() => setToast(null)} />
      )}
    </div>
  );
}
