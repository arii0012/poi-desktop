import type { EngineState } from '../types';

function base(over: Partial<EngineState> & { features?: Partial<EngineState['features']> }): EngineState {
  const features = {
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
    sceneLeaves: false,
    sceneDust: false,
    sceneTunnel: false,
    audioReactive: false,
    widgetClock: true,
    widgetDate: true,
    widgetMusic: false,
    widgetFps: false,
    autoPauseGame: true,
    dimUnderIcons: false,
    ...(over.features || {}),
  };
  return {
    features,
    color: over.color || {
      hue: 0.58, saturation: 0.85, value: 0.95,
      roughness: 0.32, metallic: 0.15, emission: 0, ao: 1,
    },
    lightDir: over.lightDir || [0.45, 0.75, 0.4],
    performance: over.performance || 'balance',
    weatherIntensity: over.weatherIntensity || {
      precip: 0.7, aurora: 0.85, wind: 0.5, rays: 0.6,
    },
  };
}

export interface BuiltInPreset {
  id: string;
  name: string;
  nameRu: string;
  emoji: string;
  state: EngineState;
}

export const BUILTIN_PRESETS: BuiltInPreset[] = [
  {
    id: 'cosmic-sphere',
    name: 'Cosmic Sphere',
    nameRu: 'Космическая сфера',
    emoji: '🔮',
    state: base({
      features: { scenePbr: true, camOrbit: true, sceneParticles: true },
      color: { hue: 0.62, saturation: 0.9, value: 0.95, roughness: 0.2, metallic: 0.7, emission: 0.15, ao: 1 },
    }),
  },
  {
    id: 'ocean-dusk',
    name: 'Ocean Dusk',
    nameRu: 'Океан на закате',
    emoji: '🌅',
    state: base({
      features: { sceneOcean: true, scenePbr: false, camLevitation: true, camOrbit: false },
      color: { hue: 0.08, saturation: 0.85, value: 0.9, roughness: 0.4, metallic: 0.1, emission: 0.2, ao: 1 },
    }),
  },
  {
    id: 'aurora-night',
    name: 'Aurora Night',
    nameRu: 'Северное сияние',
    emoji: '🌌',
    state: base({
      features: { scenePbr: false, camOrbit: true, widgetClock: true },
      weatherIntensity: { precip: 0.2, aurora: 1, wind: 0.3, rays: 0 },
    }),
  },
  {
    id: 'black-hole',
    name: 'Event Horizon',
    nameRu: 'Горизонт событий',
    emoji: '🕳️',
    state: base({
      features: { sceneBlackhole: true, scenePbr: false, camOrbit: false },
    }),
  },
  {
    id: 'cyber-glitch',
    name: 'Cyber Glitch',
    nameRu: 'Кибер-глитч',
    emoji: '📺',
    state: base({
      features: { scenePbr: true, postGlitch: true, postCrt: true, audioReactive: true, camBreathing: true },
      color: { hue: 0.85, saturation: 1, value: 1, roughness: 0.15, metallic: 0.9, emission: 0.5, ao: 1 },
    }),
  },
  {
    id: 'forest-planet',
    name: 'Forest Planet',
    nameRu: 'Лесная планета',
    emoji: '🌍',
    state: base({
      features: { scenePlanet: true, scenePbr: false, sceneLeaves: true, camOrbit: true },
      color: { hue: 0.28, saturation: 0.7, value: 0.8, roughness: 0.8, metallic: 0.05, emission: 0, ao: 1 },
    }),
  },
  {
    id: 'autumn',
    name: 'Autumn Drift',
    nameRu: 'Осенний дрейф',
    emoji: '🍂',
    state: base({
      features: { sceneLeaves: true, scenePbr: true, camLevitation: true },
      color: { hue: 0.07, saturation: 0.9, value: 0.9, roughness: 0.5, metallic: 0.1, emission: 0.05, ao: 1 },
    }),
  },
  {
    id: 'golden-hour',
    name: 'Golden Hour',
    nameRu: 'Золотой час',
    emoji: '☀️',
    state: base({
      features: { scenePbr: true, sceneDust: true, camOrbit: true },
      color: { hue: 0.1, saturation: 0.85, value: 1, roughness: 0.35, metallic: 0.2, emission: 0.25, ao: 1 },
      weatherIntensity: { precip: 0, aurora: 0, wind: 0.3, rays: 1 },
    }),
  },
  {
    id: 'minimal',
    name: 'Minimal',
    nameRu: 'Минимализм',
    emoji: '⚪',
    state: base({
      features: { scenePbr: true, camOrbit: false, camLevitation: true, widgetClock: true, widgetDate: true, widgetMusic: false },
      color: { hue: 0.6, saturation: 0.15, value: 0.95, roughness: 0.6, metallic: 0.05, emission: 0, ao: 1 },
      performance: 'eco',
    }),
  },
  {
    id: 'neuro-tunnel',
    name: 'Neuro Tunnel',
    nameRu: 'Нейро-туннель',
    emoji: '🌀',
    state: base({
      features: { sceneTunnel: true, scenePbr: false, camOrbit: false, audioReactive: true, postCrt: true },
    }),
  },
  {
    id: 'snow-calm',
    name: 'Snow Calm',
    nameRu: 'Тихий снег',
    emoji: '❄️',
    state: base({
      features: { scenePbr: true, camBreathing: true },
      color: { hue: 0.55, saturation: 0.2, value: 0.95, roughness: 0.45, metallic: 0.1, emission: 0.05, ao: 1 },
      weatherIntensity: { precip: 1, aurora: 0.3, wind: 0.2, rays: 0.1 },
    }),
  },
  {
    id: 'party',
    name: 'Party Reactive',
    nameRu: 'Вечеринка',
    emoji: '🎉',
    state: base({
      features: {
        scenePbr: true, sceneParticles: true, audioReactive: true,
        postGlitch: true, camBreathing: true, widgetMusic: true,
      },
      color: { hue: 0.9, saturation: 1, value: 1, roughness: 0.2, metallic: 0.6, emission: 0.7, ao: 1 },
      performance: 'ultra',
    }),
  },
];
