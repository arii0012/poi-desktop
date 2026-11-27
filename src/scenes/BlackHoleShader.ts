import * as THREE from 'three';

/** Full-screen raymarched black hole (accretion disk + lensing) */
export const BlackHoleMaterial = new THREE.ShaderMaterial({
  uniforms: {
    uTime: { value: 0 },
    uResolution: { value: new THREE.Vector2(1, 1) },
    uBass: { value: 0 },
  },
  vertexShader: /* glsl */ `
    varying vec2 vUv;
    void main() {
      vUv = uv;
      gl_Position = vec4(position.xy, 0.0, 1.0);
    }
  `,
  fragmentShader: /* glsl */ `
    precision highp float;
    uniform float uTime;
    uniform vec2 uResolution;
    uniform float uBass;
    varying vec2 vUv;

    #define MAX_STEPS 48
    #define MAX_DIST 20.0

    float hash(vec2 p) {
      return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
    }

    float noise(vec2 p) {
      vec2 i = floor(p);
      vec2 f = fract(p);
      f = f * f * (3.0 - 2.0 * f);
      return mix(
        mix(hash(i), hash(i + vec2(1,0)), f.x),
        mix(hash(i + vec2(0,1)), hash(i + vec2(1,1)), f.x),
        f.y
      );
    }

    void main() {
      vec2 uv = (vUv - 0.5) * vec2(uResolution.x / uResolution.y, 1.0);
      vec3 ro = vec3(0.0, 0.15, 4.2);
      vec3 rd = normalize(vec3(uv, -1.4));

      // Bend rays toward center (simple gravitational lensing)
      float r0 = length(uv);
      float bend = 0.22 / (r0 + 0.18);
      rd.xy -= normalize(uv + 1e-5) * bend * 0.35;

      vec3 col = vec3(0.02, 0.025, 0.04);

      // Accretion disk via ray-plane intersection
      float tPlane = -ro.y / rd.y;
      if (tPlane > 0.0) {
        vec3 p = ro + rd * tPlane;
        float dist = length(p.xz);
        if (dist > 1.15 && dist < 3.4) {
          float angle = atan(p.z, p.x);
          float n = noise(vec2(angle * 3.0 + uTime * 1.5, dist * 2.0 - uTime));
          float n2 = noise(vec2(angle * 5.0 - uTime, dist * 3.0));
          float ring = smoothstep(3.4, 2.2, dist) * smoothstep(1.15, 1.5, dist);
          float heat = pow(1.0 - abs(dist - 1.9) / 1.5, 2.0);
          vec3 diskCol = mix(vec3(1.0, 0.35, 0.05), vec3(1.0, 0.85, 0.4), n);
          diskCol = mix(diskCol, vec3(0.4, 0.6, 1.0), n2 * 0.3);
          float pulse = 1.0 + uBass * 1.8;
          col += diskCol * ring * heat * (0.7 + n * 0.6) * pulse;
        }
      }

      // Event horizon
      float hole = smoothstep(0.55, 0.25, r0);
      col *= 1.0 - hole * 0.95;
      col += vec3(0.0) * hole;

      // Photon ring
      float ring = smoothstep(0.08, 0.0, abs(r0 - 0.62));
      col += vec3(1.0, 0.7, 0.3) * ring * (1.2 + uBass);

      // Stars
      float stars = step(0.997, hash(floor(uv * 80.0)));
      col += stars * 0.7 * (1.0 - hole);

      // Vignette
      col *= 1.0 - length(uv) * 0.25;

      gl_FragColor = vec4(col, 1.0);
    }
  `,
  depthWrite: false,
  depthTest: false,
});
