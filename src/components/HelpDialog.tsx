import './HelpDialog.css';

const HELP: Record<string, { title: string; body: string }> = {
  camOrbit: {
    title: 'Camera · Orbit',
    body: 'Camera continuously orbits around the center. Great for showcasing a single object. Adjust speed & radius later in advanced settings.',
  },
  camLevitation: {
    title: 'Camera · Levitation',
    body: 'Gentle floating motion on all axes. Creates a calm, living feel without spinning the model.',
  },
  camBreathing: {
    title: 'Camera · Breathing',
    body: 'FOV and distance pulse rhythmically — the scene feels like it is breathing. Perfect for meditative wallpapers.',
  },
  postAscii: {
    title: 'Post · ASCII',
    body: 'Scene is rendered and then replaced by characters according to luminance of each cell. Classic terminal aesthetic.',
  },
  postGlitch: {
    title: 'Post · Glitch',
    body: 'Chromatic aberration + horizontal tears. Can be triggered by timer or interaction.',
  },
  postCrt: {
    title: 'Post · CRT',
    body: 'Curved screen, scanlines and slight flicker. Nostalgic CRT monitor look.',
  },
  sceneBlackhole: {
    title: 'Scene · Black Hole',
    body: 'Raymarched black hole with gravitational lensing and animated accretion disk.',
  },
  sceneParticles: {
    title: 'Scene · Particles',
    body: 'Tens of thousands of points driven by Curl Noise. Smooth vortical motion.',
  },
  scenePbr: {
    title: 'Scene · PBR Sphere',
    body: 'Physically-based rendered sphere. Change color, roughness, metalness and emission in Color Studio.',
  },
  color: {
    title: 'Color Studio',
    body: 'Drag on the sphere to move the light and change material parameters. Hue slider with precise picking. Modes: Moon (AO), Drop (saturation), Sun (emission).',
  },
  perf: {
    title: 'Performance',
    body: 'Eco 30 FPS · Balance 60 FPS · Ultra unlocked. Auto mode can later watch GPU load and temperature.',
  },
};

interface Props {
  featureId: string;
  onClose: () => void;
}

export function HelpDialog({ featureId, onClose }: Props) {
  const info = HELP[featureId] ?? { title: 'Help', body: 'No description yet.' };

  return (
    <div className="help-overlay" onClick={onClose}>
      <div className="help-card glass" onClick={(e) => e.stopPropagation()}>
        <div className="help-title">{info.title}</div>
        <div className="help-body">{info.body}</div>
        <button className="help-close" onClick={onClose}>Close</button>
      </div>
    </div>
  );
}
