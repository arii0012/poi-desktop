import { useState, useCallback } from 'react';
import { SceneCanvas } from './components/SceneCanvas';
import { GlassySidebar } from './components/GlassySidebar';
import { ColorSphereStudio } from './components/ColorSphereStudio';
import { HelpDialog } from './components/HelpDialog';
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
  performance: 'balance', // eco | balance | ultra
};

export default function App() {
  const [state, setState] = useState<EngineState>(initialState);
  const [helpId, setHelpId] = useState<string | null>(null);
  const [showColorStudio, setShowColorStudio] = useState(true);

  const update = useCallback((patch: Partial<EngineState>) => {
    setState((s) => ({ ...s, ...patch }));
  }, []);

  const toggleFeature = useCallback((key: keyof EngineState['features']) => {
    setState((s) => ({
      ...s,
      features: { ...s.features, [key]: !s.features[key] },
    }));
  }, []);

  return (
    <div style={{ width: '100%', height: '100%', position: 'relative' }}>
      {/* 3D Scene (full window) */}
      <SceneCanvas state={state} />

      {/* Color Studio (left / center) */}
      {showColorStudio && (
        <ColorSphereStudio
          color={state.color}
          lightDir={state.lightDir}
          onColorChange={(color) => update({ color })}
          onLightDirChange={(lightDir) => update({ lightDir })}
        />
      )}

      {/* Glassy Sidebar */}
      <GlassySidebar
        features={state.features}
        performance={state.performance}
        onToggleFeature={toggleFeature}
        onPerformanceChange={(p) => update({ performance: p })}
        onHelp={(id) => setHelpId(id)}
        onOpenColorStudio={() => setShowColorStudio((v) => !v)}
      />

      {/* Help dialog */}
      {helpId && (
        <HelpDialog featureId={helpId} onClose={() => setHelpId(null)} />
      )}
    </div>
  );
}
