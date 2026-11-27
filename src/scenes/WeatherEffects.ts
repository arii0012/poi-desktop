import * as THREE from 'three';

export type WeatherKind = 'clear' | 'clouds' | 'rain' | 'snow' | 'storm' | 'fog' | 'aurora';

export function weatherCodeToKind(code: number, isDay: boolean): WeatherKind {
  if (code === 0 || code === 1) return isDay ? 'clear' : 'aurora';
  if (code === 2 || code === 3) return 'clouds';
  if (code >= 45 && code < 50) return 'fog';
  if (code >= 51 && code < 70) return 'rain';
  if (code >= 71 && code < 80) return 'snow';
  if (code >= 80 && code < 90) return 'rain';
  if (code >= 95) return 'storm';
  return isDay ? 'clear' : 'aurora';
}

/** Particle field for rain / snow / leaves / sand */
export function createWeatherParticles(
  kind: WeatherKind,
  count = 1200
): { points: THREE.Points; update: (t: number, intensity: number) => void } {
  const positions = new Float32Array(count * 3);
  const speeds = new Float32Array(count);

  for (let i = 0; i < count; i++) {
    positions[i * 3] = (Math.random() - 0.5) * 16;
    positions[i * 3 + 1] = Math.random() * 10 - 2;
    positions[i * 3 + 2] = (Math.random() - 0.5) * 16;
    speeds[i] = 0.5 + Math.random();
  }

  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.BufferAttribute(positions, 3));

  let color = 0xaaccff;
  let size = 0.04;
  let opacity = 0.75;

  if (kind === 'rain' || kind === 'storm') {
    color = 0x88aacc;
    size = 0.03;
  } else if (kind === 'snow') {
    color = 0xffffff;
    size = 0.05;
  } else if (kind === 'clear') {
    // sun dust / sand
    color = 0xffe0a0;
    size = 0.025;
    opacity = 0.4;
  } else if (kind === 'clouds' || kind === 'fog') {
    color = 0xccddee;
    size = 0.08;
    opacity = 0.25;
  }

  const mat = new THREE.PointsMaterial({
    color,
    size,
    transparent: true,
    opacity,
    depthWrite: false,
  });

  const points = new THREE.Points(geo, mat);

  const update = (t: number, intensity: number) => {
    const pos = geo.attributes.position as THREE.BufferAttribute;
    const arr = pos.array as Float32Array;
    const fall =
      kind === 'snow' ? 0.015 :
      kind === 'rain' || kind === 'storm' ? 0.08 :
      kind === 'clear' ? 0.008 : 0.02;

    for (let i = 0; i < count; i++) {
      const sp = speeds[i] * (0.6 + intensity);
      arr[i * 3 + 1] -= fall * sp;
      if (kind === 'rain' || kind === 'storm') {
        arr[i * 3] += 0.01 * sp; // wind
      }
      if (kind === 'snow') {
        arr[i * 3] += Math.sin(t + i) * 0.003;
      }
      if (arr[i * 3 + 1] < -3) {
        arr[i * 3 + 1] = 8;
        arr[i * 3] = (Math.random() - 0.5) * 16;
        arr[i * 3 + 2] = (Math.random() - 0.5) * 16;
      }
    }
    pos.needsUpdate = true;
    mat.opacity = opacity * (0.5 + intensity * 0.5);
  };

  return { points, update };
}

/** Aurora borealis fullscreen-ish curtain (shader plane) */
export function createAuroraMaterial(): THREE.ShaderMaterial {
  return new THREE.ShaderMaterial({
    transparent: true,
    depthWrite: false,
    side: THREE.DoubleSide,
    uniforms: {
      uTime: { value: 0 },
      uIntensity: { value: 1 },
    },
    vertexShader: /* glsl */ `
      varying vec2 vUv;
      void main() {
        vUv = uv;
        gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
      }
    `,
    fragmentShader: /* glsl */ `
      uniform float uTime;
      uniform float uIntensity;
      varying vec2 vUv;

      float hash(vec2 p) {
        return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
      }
      float noise(vec2 p) {
        vec2 i = floor(p);
        vec2 f = fract(p);
        f = f * f * (3.0 - 2.0 * f);
        return mix(mix(hash(i), hash(i + vec2(1,0)), f.x),
                   mix(hash(i + vec2(0,1)), hash(i + vec2(1,1)), f.x), f.y);
      }

      void main() {
        vec2 uv = vUv;
        float n = noise(vec2(uv.x * 3.0 + uTime * 0.15, uv.y * 2.0 - uTime * 0.05));
        float n2 = noise(vec2(uv.x * 5.0 - uTime * 0.1, uv.y * 3.0));
        float band = smoothstep(0.2, 0.7, uv.y) * smoothstep(1.0, 0.55, uv.y);
        float wave = sin(uv.x * 6.0 + uTime + n * 4.0) * 0.5 + 0.5;
        float a = band * wave * (0.4 + n * 0.6) * (0.5 + n2 * 0.5) * uIntensity;

        vec3 col = mix(vec3(0.1, 0.9, 0.5), vec3(0.4, 0.2, 1.0), n2);
        col = mix(col, vec3(0.2, 1.0, 0.8), wave * 0.4);

        gl_FragColor = vec4(col, a * 0.85);
      }
    `,
  });
}

/** God rays / sun shafts simple additive plane */
export function createSunRaysMaterial(): THREE.ShaderMaterial {
  return new THREE.ShaderMaterial({
    transparent: true,
    depthWrite: false,
    blending: THREE.AdditiveBlending,
    uniforms: {
      uTime: { value: 0 },
      uIntensity: { value: 0.5 },
    },
    vertexShader: /* glsl */ `
      varying vec2 vUv;
      void main() {
        vUv = uv;
        gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
      }
    `,
    fragmentShader: /* glsl */ `
      uniform float uTime;
      uniform float uIntensity;
      varying vec2 vUv;
      void main() {
        vec2 uv = vUv - 0.5;
        float angle = atan(uv.y, uv.x);
        float rays = pow(abs(sin(angle * 8.0 + uTime * 0.3)), 4.0);
        float dist = length(uv);
        float fall = smoothstep(0.7, 0.05, dist);
        float a = rays * fall * uIntensity * 0.35;
        gl_FragColor = vec4(1.0, 0.92, 0.7, a);
      }
    `,
  });
}


/** Dedicated autumn leaves field */
export function createLeavesParticles(count = 500) {
  const { points, update: baseUpdate } = createWeatherParticles('clouds', count);
  const mat = points.material as THREE.PointsMaterial;
  mat.color.set(0xc45a1a);
  mat.size = 0.1;
  mat.opacity = 0.9;
  const update = (t: number, intensity: number) => {
    baseUpdate(t, intensity * 0.6);
    points.rotation.y = t * 0.02;
  };
  return { points, update };
}

/** Fine dust / pollen */
export function createDustParticles(count = 900) {
  const { points, update: baseUpdate } = createWeatherParticles('clear', count);
  const mat = points.material as THREE.PointsMaterial;
  mat.color.set(0xd4c4a0);
  mat.size = 0.022;
  mat.opacity = 0.5;
  const update = (t: number, intensity: number) => {
    baseUpdate(t * 0.5, intensity * 0.4);
  };
  return { points, update };
}
