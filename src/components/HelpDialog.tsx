import './HelpDialog.css';

const HELP: Record<string, { title: string; body: string }> = {
  camOrbit: { title: 'Camera · Orbit', body: 'Camera continuously orbits around the center. Great for showcasing objects.' },
  camLevitation: { title: 'Camera · Levitation', body: 'Gentle floating motion on all axes — calm, living feel.' },
  camBreathing: { title: 'Camera · Breathing', body: 'FOV pulses rhythmically. Reacts to audio bass when Audio React is on.' },
  postAscii: { title: 'Post · ASCII', body: 'Character overlay aesthetic (bloom boost). Full glyph atlas can be expanded later.' },
  postGlitch: { title: 'Post · Glitch', body: 'Real GlitchEffect from postprocessing — tears, RGB shift, triggered randomly.' },
  postCrt: { title: 'Post · CRT', body: 'Chromatic aberration + film noise for a CRT monitor look.' },
  sceneBlackhole: { title: 'Scene · Black Hole', body: 'Raymarched-style black hole with accretion disk, photon ring and gravitational lensing. Reacts to bass.' },
  scenePlanet: { title: 'Scene · Planet', body: 'Procedural planet with cloud layer and atmosphere glow.' },
  sceneOcean: { title: 'Scene · Ocean', body: 'Animated vertex-wave ocean with foam and specular sparkle. Bass makes waves higher.' },
  sceneParticles: { title: 'Scene · Particles', body: 'Thousands of drifting points. Size pulses with audio.' },
  scenePbr: { title: 'Scene · PBR Sphere', body: 'Physically-based sphere controlled by Color Studio.' },
  audioReactive: { title: 'Audio Reactive', body: 'Listens to microphone / Stereo Mix. Works with Spotify, Yandex Music, browser — enable Stereo Mix or virtual cable on Windows.' },
  widgetClock: { title: 'Widget · Clock', body: 'Large glass clock overlay on the scene.' },
  widgetDate: { title: 'Widget · Date', body: 'Current date under the clock.' },
  widgetMusic: { title: 'Widget · Music Bars', body: 'Live frequency bars from audio input.' },
  widgetFps: { title: 'Widget · FPS', body: 'Shows current frames per second.' },
  color: { title: 'Color Studio', body: 'Drag sphere for light & materials. Hue slider. Modes: Moon (AO), Drop (sat), Sun (emission).' },
  sceneLeaves: { title: 'Leaves', body: 'Autumn leaves particle field — independent of weather. Soft tumbling drift.' },
  sceneDust: { title: 'Dust', body: 'Fine floating dust / pollen. Good for warm daylight scenes.' },
  dimUnderIcons: { title: 'Dim under icons', body: 'Soft radial dim so desktop icons stay readable over bright wallpapers.' },
  autoPauseGame: { title: 'Auto-pause', body: 'Automatically pauses live wallpaper when a fullscreen game or app is detected (Windows).' },
  perf: { title: 'Performance', body: 'Eco (half FPS) · Balance · Ultra. Use Eco on weak GPUs.' },
};

interface Props { featureId: string; onClose: () => void; }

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
