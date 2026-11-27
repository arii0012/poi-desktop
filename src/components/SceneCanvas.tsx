import { useRef, useEffect } from 'react';
import * as THREE from 'three';
import type { EngineState } from '../types';

interface Props {
  state: EngineState;
}

export function SceneCanvas({ state }: Props) {
  const mountRef = useRef<HTMLDivElement>(null);
  const stateRef = useRef(state);
  stateRef.current = state;

  useEffect(() => {
    const mount = mountRef.current;
    if (!mount) return;

    // Renderer
    const renderer = new THREE.WebGLRenderer({
      antialias: true,
      powerPreference: 'high-performance',
      alpha: false,
    });
    renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
    renderer.setSize(mount.clientWidth, mount.clientHeight);
    renderer.outputColorSpace = THREE.SRGBColorSpace;
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.1;
    mount.appendChild(renderer.domElement);

    // Scene
    const scene = new THREE.Scene();
    scene.background = new THREE.Color(0x07090f);

    // Camera
    const camera = new THREE.PerspectiveCamera(
      45,
      mount.clientWidth / mount.clientHeight,
      0.1,
      100
    );
    camera.position.set(0, 0.6, 4.2);

    // Lights
    const ambient = new THREE.AmbientLight(0x222233, 0.4);
    scene.add(ambient);

    const key = new THREE.DirectionalLight(0xfff5e8, 2.2);
    key.position.set(2, 3, 2);
    scene.add(key);

    const fill = new THREE.DirectionalLight(0x6688ff, 0.5);
    fill.position.set(-2, 0.5, -1);
    scene.add(fill);

    // PBR Sphere
    const sphereGeo = new THREE.SphereGeometry(1, 64, 64);
    const sphereMat = new THREE.MeshStandardMaterial({
      color: new THREE.Color().setHSL(0.58, 0.85, 0.55),
      roughness: 0.32,
      metalness: 0.15,
      envMapIntensity: 1.0,
    });
    const sphere = new THREE.Mesh(sphereGeo, sphereMat);
    scene.add(sphere);

    // Soft ground reflection (simple plane)
    const ground = new THREE.Mesh(
      new THREE.CircleGeometry(3.5, 64),
      new THREE.MeshStandardMaterial({
        color: 0x0a0c14,
        roughness: 0.9,
        metalness: 0.1,
      })
    );
    ground.rotation.x = -Math.PI / 2;
    ground.position.y = -1.15;
    scene.add(ground);

    // Particles
    const particleCount = 1800;
    const positions = new Float32Array(particleCount * 3);
    for (let i = 0; i < particleCount; i++) {
      positions[i * 3] = (Math.random() - 0.5) * 10;
      positions[i * 3 + 1] = (Math.random() - 0.5) * 6;
      positions[i * 3 + 2] = (Math.random() - 0.5) * 10;
    }
    const pGeo = new THREE.BufferGeometry();
    pGeo.setAttribute('position', new THREE.BufferAttribute(positions, 3));
    const pMat = new THREE.PointsMaterial({
      size: 0.025,
      color: 0x88aaff,
      transparent: true,
      opacity: 0.7,
      depthWrite: false,
    });
    const particles = new THREE.Points(pGeo, pMat);
    particles.visible = false;
    scene.add(particles);

    // Simple black-hole disc (placeholder)
    const disc = new THREE.Mesh(
      new THREE.RingGeometry(1.3, 2.6, 64),
      new THREE.MeshBasicMaterial({
        color: 0xff6622,
        side: THREE.DoubleSide,
        transparent: true,
        opacity: 0.7,
      })
    );
    disc.rotation.x = Math.PI / 2.3;
    disc.visible = false;
    scene.add(disc);

    // Resize
    const onResize = () => {
      const w = mount.clientWidth;
      const h = mount.clientHeight;
      camera.aspect = w / h;
      camera.updateProjectionMatrix();
      renderer.setSize(w, h);
    };
    window.addEventListener('resize', onResize);

    // Animation
    let frame = 0;
    let raf = 0;
    const clock = new THREE.Clock();

    const animate = () => {
      raf = requestAnimationFrame(animate);
      const t = clock.getElapsedTime();
      const s = stateRef.current;

      // Performance throttle
      frame++;
      const skip =
        s.performance === 'eco' ? frame % 2 !== 0 :
        s.performance === 'balance' ? false : false;
      if (skip) return;

      // Camera behaviours
      let radius = 4.2;
      let fov = 45;

      if (s.features.camOrbit) {
        camera.position.x = Math.sin(t * 0.25) * radius;
        camera.position.z = Math.cos(t * 0.25) * radius;
        camera.position.y = 0.55 + Math.sin(t * 0.4) * 0.15;
      }
      if (s.features.camLevitation) {
        camera.position.y += Math.sin(t * 0.8) * 0.01;
      }
      if (s.features.camBreathing) {
        fov = 45 + Math.sin(t * 0.9) * 3;
        camera.fov = fov;
        camera.updateProjectionMatrix();
      }

      camera.lookAt(0, 0, 0);

      // Material from Color Studio
      const { hue, saturation, value, roughness, metallic, emission } = s.color;
      sphereMat.color.setHSL(hue, saturation, value * 0.55);
      sphereMat.roughness = roughness;
      sphereMat.metalness = metallic;
      sphereMat.emissive.setHSL(hue, saturation, emission * 0.4);
      sphereMat.emissiveIntensity = emission;

      // Light direction
      key.position.set(
        s.lightDir[0] * 4,
        s.lightDir[1] * 4,
        s.lightDir[2] * 4
      );

      // Features visibility
      sphere.visible = s.features.scenePbr;
      particles.visible = s.features.sceneParticles;
      disc.visible = s.features.sceneBlackhole;

      // Simple particle drift
      if (particles.visible) {
        const pos = pGeo.attributes.position as THREE.BufferAttribute;
        for (let i = 0; i < particleCount; i++) {
          pos.array[i * 3 + 1] += Math.sin(t + i) * 0.0015;
        }
        pos.needsUpdate = true;
        particles.rotation.y = t * 0.03;
      }

      if (disc.visible) {
        disc.rotation.z = t * 0.4;
      }

      renderer.render(scene, camera);
    };
    animate();

    return () => {
      cancelAnimationFrame(raf);
      window.removeEventListener('resize', onResize);
      renderer.dispose();
      sphereGeo.dispose();
      sphereMat.dispose();
      pGeo.dispose();
      pMat.dispose();
      mount.removeChild(renderer.domElement);
    };
  }, []);

  return (
    <div
      ref={mountRef}
      style={{
        position: 'absolute',
        inset: 0,
        zIndex: 1,
      }}
    />
  );
}
