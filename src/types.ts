export interface ColorState {
  hue: number;
  saturation: number;
  value: number;
  roughness: number;
  metallic: number;
  emission: number;
  ao: number;
}

export interface FeatureFlags {
  camOrbit: boolean;
  camLevitation: boolean;
  camBreathing: boolean;
  postAscii: boolean;
  postGlitch: boolean;
  postCrt: boolean;
  sceneBlackhole: boolean;
  sceneParticles: boolean;
  scenePbr: boolean;
  scenePlanet: boolean;
  sceneOcean: boolean;
  audioReactive: boolean;
  widgetClock: boolean;
  widgetDate: boolean;
  widgetMusic: boolean;
  widgetFps: boolean;
}

export type PerformanceProfile = 'eco' | 'balance' | 'ultra';

export interface EngineState {
  features: FeatureFlags;
  color: ColorState;
  lightDir: [number, number, number];
  performance: PerformanceProfile;
}
