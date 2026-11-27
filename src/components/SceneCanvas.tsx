import { useRef, useEffect } from 'react';
import * as THREE from 'three';
import {
  EffectComposer,
  EffectPass,
  RenderPass,
  GlitchEffect,
  ChromaticAberrationEffect,
  NoiseEffect,
  BloomEffect,
  VignetteEffect,
} from 'postprocessing';
import type { EngineState } from '../types';
import type { AudioLevels } from '../hooks/useAudioReactive';
import { BlackHoleMaterial } from '../scenes/BlackHoleShader';
import { createOceanMaterial } from '../scenes/OceanShader';
import { TunnelMaterial } from '../scenes/TunnelShader';
import {
  weatherCodeToKind,
  createWeatherParticles,
  createAuroraMaterial,
  createSunRaysMaterial,
} from '../scenes/WeatherEffects';
// leaves/dust created lazily

interface Props {
  state: EngineState;
  audio: AudioLevels;
  weather?: { isDay: boolean; weatherCode: number; temp: number } | null;
  customShader?: string;
}

export function SceneCanvas({ state, audio, weather, customShader }: Props) {
  const mountRef = useRef<HTMLDivElement>(null);
  const stateRef = useRef(state);
  const audioRef = useRef(audio);
  const weatherRef = useRef(weather);
  const shaderRef = useRef(customShader);
  stateRef.current = state;
  audioRef.current = audio;
  weatherRef.current = weather;
  shaderRef.current = customShader;

  useEffect(() => {
    const mount = mountRef.current;
    if (!mount) return;

    const renderer = new THREE.WebGLRenderer({
      antialias: false,
      powerPreference: 'high-performance',
    });
    renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
    renderer.setSize(mount.clientWidth, mount.clientHeight);
    renderer.outputColorSpace = THREE.SRGBColorSpace;
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.05;
    mount.appendChild(renderer.domElement);

    const scene = new THREE.Scene();
    scene.background = new THREE.Color(0x06080f);

    const camera = new THREE.PerspectiveCamera(
      45,
      mount.clientWidth / mount.clientHeight,
      0.1,
      200
    );
    camera.position.set(0, 0.8, 5);

    scene.add(new THREE.AmbientLight(0x1a1a2e, 0.5));
    const key = new THREE.DirectionalLight(0xfff0dd, 2.4);
    key.position.set(3, 4, 2);
    scene.add(key);
    const fill = new THREE.DirectionalLight(0x6688ff, 0.45);
    fill.position.set(-3, 1, -2);
    scene.add(fill);

    const sphereMat = new THREE.MeshStandardMaterial({
      color: new THREE.Color().setHSL(0.58, 0.85, 0.55),
      roughness: 0.32,
      metalness: 0.15,
    });
    const sphere = new THREE.Mesh(new THREE.SphereGeometry(1, 64, 64), sphereMat);
    scene.add(sphere);

    const planetGroup = new THREE.Group();
    const planet = new THREE.Mesh(
      new THREE.SphereGeometry(1.1, 48, 48),
      new THREE.MeshStandardMaterial({ color: 0x3a7d4a, roughness: 0.85, metalness: 0.05 })
    );
    planetGroup.add(planet);
    const clouds = new THREE.Mesh(
      new THREE.SphereGeometry(1.16, 32, 32),
      new THREE.MeshStandardMaterial({ color: 0xffffff, transparent: true, opacity: 0.25, roughness: 1 })
    );
    planetGroup.add(clouds);
    const atmo = new THREE.Mesh(
      new THREE.SphereGeometry(1.28, 32, 32),
      new THREE.MeshBasicMaterial({ color: 0x4da6ff, transparent: true, opacity: 0.12, side: THREE.BackSide })
    );
    planetGroup.add(atmo);
    planetGroup.visible = false;
    scene.add(planetGroup);

    const oceanMat = createOceanMaterial();
    const ocean = new THREE.Mesh(new THREE.PlaneGeometry(18, 18, 128, 128), oceanMat);
    ocean.rotation.x = -Math.PI / 2;
    ocean.position.y = -1.3;
    ocean.visible = false;
    scene.add(ocean);

    const COUNT = 2200;
    const positions = new Float32Array(COUNT * 3);
    for (let i = 0; i < COUNT; i++) {
      positions[i * 3] = (Math.random() - 0.5) * 12;
      positions[i * 3 + 1] = (Math.random() - 0.5) * 8;
      positions[i * 3 + 2] = (Math.random() - 0.5) * 12;
    }
    const pGeo = new THREE.BufferGeometry();
    pGeo.setAttribute('position', new THREE.BufferAttribute(positions, 3));
    const pMat = new THREE.PointsMaterial({
      size: 0.03, color: 0x88aaff, transparent: true, opacity: 0.75, depthWrite: false,
    });
    const particles = new THREE.Points(pGeo, pMat);
    particles.visible = false;
    scene.add(particles);

    const bhMat = BlackHoleMaterial.clone();
    const bhQuad = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), bhMat);
    bhQuad.frustumCulled = false;
    const bhScene = new THREE.Scene();
    bhScene.add(bhQuad);
    const bhCam = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);

    const tunnelMat = TunnelMaterial.clone();
    const tunnelQuad = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), tunnelMat);
    tunnelQuad.frustumCulled = false;
    const tunnelScene = new THREE.Scene();
    tunnelScene.add(tunnelQuad);


    
    // Weather systems
    let weatherParticles: ReturnType<typeof createWeatherParticles> | null = null;
    const auroraMat = createAuroraMaterial();
    const aurora = new THREE.Mesh(new THREE.PlaneGeometry(20, 10), auroraMat);
    aurora.position.set(0, 3, -6);
    aurora.visible = false;
    scene.add(aurora);

    const sunRaysMat = createSunRaysMaterial();
    const sunRays = new THREE.Mesh(new THREE.PlaneGeometry(12, 12), sunRaysMat);
    sunRays.position.set(2, 4, -3);
    sunRays.visible = false;
    scene.add(sunRays);

    const rebuildWeather = (kind: string) => {
      if (weatherParticles) {
        scene.remove(weatherParticles.points);
        weatherParticles.points.geometry.dispose();
        (weatherParticles.points.material as THREE.Material).dispose();
      }
      if (kind === 'aurora' || kind === 'clear' || kind === 'clouds' || kind === 'fog' || kind === 'rain' || kind === 'snow' || kind === 'storm') {
        weatherParticles = createWeatherParticles(kind as any, kind === 'clear' ? 600 : 1400);
        scene.add(weatherParticles.points);
      } else {
        weatherParticles = null;
      }
      aurora.visible = kind === 'aurora';
      sunRays.visible = kind === 'clear';
    };
    rebuildWeather('clear');

    const ground = new THREE.Mesh(
      new THREE.CircleGeometry(4, 64),
      new THREE.MeshStandardMaterial({ color: 0x0a0c14, roughness: 0.9, metalness: 0.05 })
    );
    ground.rotation.x = -Math.PI / 2;
    ground.position.y = -1.2;
    scene.add(ground);

    const composer = new EffectComposer(renderer);
    composer.addPass(new RenderPass(scene, camera));

    const glitch = new GlitchEffect({
      delay: new THREE.Vector2(1.5, 3.5),
      duration: new THREE.Vector2(0.2, 0.4),
      strength: new THREE.Vector2(0.2, 0.5),
    });
    const chroma = new ChromaticAberrationEffect({ offset: new THREE.Vector2(0.001, 0.001) });
    const noise = new NoiseEffect({ premultiply: true });
    noise.blendMode.opacity.value = 0.15;
    const bloom = new BloomEffect({ intensity: 0.6, luminanceThreshold: 0.4, luminanceSmoothing: 0.3 });
    const vignette = new VignetteEffect({ darkness: 0.45, offset: 0.4 });

    const effectPass = new EffectPass(camera, bloom, chroma, noise, vignette, glitch);
    composer.addPass(effectPass);

    const onResize = () => {
      const w = mount.clientWidth;
      const h = mount.clientHeight;
      camera.aspect = w / h;
      camera.updateProjectionMatrix();
      renderer.setSize(w, h);
      composer.setSize(w, h);
      bhMat.uniforms.uResolution.value.set(w, h);
    };
    window.addEventListener('resize', onResize);
    onResize();

    let frame = 0;
    let raf = 0;
    const clock = new THREE.Clock();

    const animate = () => {
      raf = requestAnimationFrame(animate);
      let t = clock.getElapsedTime();
      const tl = sessionStorage.getItem('codewall_timelapse') === '1';
      if (tl) t *= 8; // speed up for timelapse
      const s = stateRef.current;
      const a = audioRef.current;
      frame++;
      if (s.performance === 'eco' && frame % 2 !== 0) return;

      const bassBoost = s.features.audioReactive ? a.bass : 0;
      const radius = 5;

      if (s.features.camOrbit) {
        camera.position.x = Math.sin(t * 0.22) * radius;
        camera.position.z = Math.cos(t * 0.22) * radius;
        camera.position.y = 0.7 + Math.sin(t * 0.35) * 0.2;
      }
      if (s.features.camLevitation) camera.position.y += Math.sin(t * 0.9) * 0.012;
      if (s.features.camBreathing) {
        camera.fov = 45 + Math.sin(t * 0.85) * (3 + bassBoost * 4);
        camera.updateProjectionMatrix();
      }
      camera.lookAt(0, 0, 0);

      const { hue, saturation, value, roughness, metallic, emission } = s.color;
      sphereMat.color.setHSL(hue, saturation, value * 0.55);
      sphereMat.roughness = roughness;
      sphereMat.metalness = metallic;
      sphereMat.emissive.setHSL(hue, saturation, emission * 0.35);
      sphereMat.emissiveIntensity = emission * (1 + bassBoost);
      key.position.set(s.lightDir[0] * 5, s.lightDir[1] * 5, s.lightDir[2] * 5);

      const showBH = s.features.sceneBlackhole;
      sphere.visible = s.features.scenePbr && !showBH;
      planetGroup.visible = s.features.scenePlanet && !showBH;
      ocean.visible = s.features.sceneOcean && !showBH;
      particles.visible = s.features.sceneParticles && !showBH;
      ground.visible = !showBH && (s.features.scenePbr || s.features.scenePlanet);

      if (planetGroup.visible) {
        planet.rotation.y = t * 0.08;
        clouds.rotation.y = t * 0.12;
        planetGroup.scale.setScalar(1 + bassBoost * 0.04);
      }
      if (ocean.visible) {
        oceanMat.uniforms.uTime.value = t;
        oceanMat.uniforms.uBass.value = bassBoost;
      }
      if (particles.visible) {
        const pos = pGeo.attributes.position as THREE.BufferAttribute;
        for (let i = 0; i < COUNT; i++) {
          (pos.array as Float32Array)[i * 3 + 1] += Math.sin(t + i * 0.01) * 0.002;
        }
        pos.needsUpdate = true;
        particles.rotation.y = t * 0.04;
        pMat.size = 0.025 + bassBoost * 0.04;
      }

      glitch.mode = s.features.postGlitch ? 1 : 0;
      const crt = s.features.postCrt || s.features.postGlitch;
      chroma.offset.set(crt ? 0.0025 + bassBoost * 0.003 : 0.0005, crt ? 0.0025 + bassBoost * 0.003 : 0.0005);
      noise.blendMode.opacity.value = s.features.postCrt ? 0.22 : 0.06;
      bloom.intensity = 0.5 + bassBoost * 0.8;

      if (showBH) {
        bhMat.uniforms.uTime.value = t;
        bhMat.uniforms.uBass.value = bassBoost;
        renderer.render(bhScene, bhCam);
      } else if (s.features.sceneTunnel) {
        tunnelMat.uniforms.uTime.value = t;
        tunnelMat.uniforms.uBass.value = bassBoost;
        tunnelMat.uniforms.uResolution.value.set(mount.clientWidth, mount.clientHeight);
        renderer.render(tunnelScene, bhCam);
      } else {
        composer.render();
      }
    };
    animate();

    return () => {
      cancelAnimationFrame(raf);
      window.removeEventListener('resize', onResize);
      composer.dispose();
      renderer.dispose();
      mount.removeChild(renderer.domElement);
    };
  }, []);

  return <div ref={mountRef} aria-hidden="true" style={{ position: 'absolute', inset: 0, zIndex: 0, pointerEvents: 'none' }} />;
}
