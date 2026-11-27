import * as THREE from 'three';

/** Fullscreen neuro / warp tunnel */
export const TunnelMaterial = new THREE.ShaderMaterial({
  uniforms: {
    uTime: { value: 0 },
    uBass: { value: 0 },
    uResolution: { value: new THREE.Vector2(1, 1) },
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
    uniform float uBass;
    uniform vec2 uResolution;
    varying vec2 vUv;

    void main() {
      vec2 uv = (vUv - 0.5) * vec2(uResolution.x / uResolution.y, 1.0);
      float r = length(uv);
      float a = atan(uv.y, uv.x);

      float speed = uTime * (1.2 + uBass * 2.0);
      float tunnel = fract(1.0 / (r + 0.15) + speed);
      float rings = smoothstep(0.1, 0.0, abs(tunnel - 0.5));
      float ribs = pow(abs(sin(a * 10.0 + speed * 2.0)), 2.0);

      vec3 col = mix(vec3(0.05, 0.0, 0.15), vec3(0.3, 0.6, 1.0), tunnel);
      col = mix(col, vec3(1.0, 0.3, 0.8), ribs * 0.4);
      col += rings * vec3(0.6, 0.9, 1.0) * (0.5 + uBass);

      float vig = smoothstep(1.2, 0.2, r);
      col *= vig;

      gl_FragColor = vec4(col, 1.0);
    }
  `,
  depthWrite: false,
  depthTest: false,
});
