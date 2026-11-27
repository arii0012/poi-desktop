import * as THREE from 'three';

/** Animated stylized ocean plane */
export function createOceanMaterial(): THREE.ShaderMaterial {
  return new THREE.ShaderMaterial({
    uniforms: {
      uTime: { value: 0 },
      uBass: { value: 0 },
      uColorDeep: { value: new THREE.Color(0x031428) },
      uColorShallow: { value: new THREE.Color(0x1a6a9a) },
    },
    vertexShader: /* glsl */ `
      uniform float uTime;
      uniform float uBass;
      varying vec2 vUv;
      varying float vWave;
      void main() {
        vUv = uv;
        vec3 p = position;
        float w1 = sin(p.x * 1.8 + uTime * 1.2) * 0.12;
        float w2 = sin(p.y * 2.4 - uTime * 0.9) * 0.08;
        float w3 = sin((p.x + p.y) * 1.1 + uTime * 0.6) * 0.06;
        vWave = w1 + w2 + w3;
        p.z += vWave * (1.0 + uBass * 0.8);
        gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0);
      }
    `,
    fragmentShader: /* glsl */ `
      uniform float uTime;
      uniform vec3 uColorDeep;
      uniform vec3 uColorShallow;
      uniform float uBass;
      varying vec2 vUv;
      varying float vWave;
      void main() {
        float fresnel = pow(1.0 - abs(vWave * 2.0), 2.0);
        vec3 col = mix(uColorDeep, uColorShallow, fresnel + vWave * 0.5);
        // Specular sparkle
        float spark = pow(max(vWave, 0.0), 3.0) * 2.5;
        col += vec3(0.7, 0.85, 1.0) * spark * (0.5 + uBass);
        // Foam lines
        float foam = smoothstep(0.14, 0.18, vWave);
        col = mix(col, vec3(0.85, 0.92, 1.0), foam * 0.5);
        gl_FragColor = vec4(col, 0.92);
      }
    `,
    transparent: true,
    side: THREE.DoubleSide,
  });
}
