import { useRef, useEffect, useCallback } from 'react';
import type { ColorState } from '../types';
import './ColorSphereStudio.css';

interface Props {
  color: ColorState;
  lightDir: [number, number, number];
  onColorChange: (c: ColorState) => void;
  onLightDirChange: (dir: [number, number, number]) => void;
}

function hsvToRgb(h: number, s: number, v: number): [number, number, number] {
  const i = Math.floor(h * 6);
  const f = h * 6 - i;
  const p = v * (1 - s);
  const q = v * (1 - f * s);
  const t = v * (1 - (1 - f) * s);
  switch (i % 6) {
    case 0: return [v, t, p];
    case 1: return [q, v, p];
    case 2: return [p, v, t];
    case 3: return [p, q, v];
    case 4: return [t, p, v];
    default: return [v, p, q];
  }
}

export function ColorSphereStudio({ color, lightDir, onColorChange, onLightDirChange }: Props) {
  const canvasRef = useRef<HTMLCanvasElement>(null);
  const modeRef = useRef<0 | 1 | 2>(2); // 0 Moon, 1 Drop, 2 Sun

  const draw = useCallback(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    const dpr = window.devicePixelRatio || 1;
    const w = canvas.clientWidth;
    const h = canvas.clientHeight;
    canvas.width = w * dpr;
    canvas.height = h * dpr;
    ctx.scale(dpr, dpr);

    ctx.clearRect(0, 0, w, h);

    const cx = w / 2;
    const cy = h * 0.38;
    const r = Math.min(w, h) * 0.28;

    // Soft shadow
    ctx.beginPath();
    ctx.arc(cx, cy + 10, r, 0, Math.PI * 2);
    ctx.fillStyle = 'rgba(0,0,0,0.35)';
    ctx.filter = 'blur(18px)';
    ctx.fill();
    ctx.filter = 'none';

    // Sphere gradient
    const [rr, gg, bb] = hsvToRgb(color.hue, color.saturation, color.value);
    const grad = ctx.createRadialGradient(
      cx - r * 0.35, cy - r * 0.35, r * 0.1,
      cx, cy, r * 1.2
    );
    grad.addColorStop(0, `rgb(${rr * 255 | 0},${gg * 255 | 0},${bb * 255 | 0})`);
    grad.addColorStop(1, `rgb(${rr * 40 | 0},${gg * 40 | 0},${bb * 40 | 0})`);

    ctx.beginPath();
    ctx.arc(cx, cy, r, 0, Math.PI * 2);
    ctx.fillStyle = grad;
    ctx.fill();

    // Specular
    const spec = ctx.createRadialGradient(
      cx - r * 0.3, cy - r * 0.35, 0,
      cx - r * 0.3, cy - r * 0.35, r * 0.35
    );
    const specAlpha = 0.55 * (1 - color.roughness);
    spec.addColorStop(0, `rgba(255,255,255,${specAlpha})`);
    spec.addColorStop(1, 'rgba(255,255,255,0)');
    ctx.beginPath();
    ctx.arc(cx - r * 0.3, cy - r * 0.35, r * 0.35, 0, Math.PI * 2);
    ctx.fillStyle = spec;
    ctx.fill();

    // Rim
    ctx.beginPath();
    ctx.arc(cx, cy, r, 0, Math.PI * 2);
    ctx.strokeStyle = 'rgba(255,255,255,0.18)';
    ctx.lineWidth = 1.5;
    ctx.stroke();

    // Hue slider
    const sliderY = h * 0.72;
    const sliderL = w * 0.12;
    const sliderR = w * 0.88;
    const sliderH = 18;

    const hueGrad = ctx.createLinearGradient(sliderL, 0, sliderR, 0);
    for (let i = 0; i <= 6; i++) {
      const [hr, hg, hb] = hsvToRgb(i / 6, 1, 1);
      hueGrad.addColorStop(i / 6, `rgb(${hr * 255 | 0},${hg * 255 | 0},${hb * 255 | 0})`);
    }
    ctx.beginPath();
    roundRect(ctx, sliderL, sliderY - sliderH / 2, sliderR - sliderL, sliderH, 9);
    ctx.fillStyle = hueGrad;
    ctx.fill();

    // Thumb
    const tx = sliderL + color.hue * (sliderR - sliderL);
    ctx.beginPath();
    ctx.arc(tx, sliderY, 11, 0, Math.PI * 2);
    ctx.fillStyle = '#fff';
    ctx.shadowColor = 'rgba(0,0,0,0.4)';
    ctx.shadowBlur = 6;
    ctx.fill();
    ctx.shadowBlur = 0;

    // Mode buttons
    const modes = ['☾', '💧', '☀'];
    const modeY = h * 0.88;
    const spacing = w / 4;
    modes.forEach((m, i) => {
      const mx = spacing * (i + 1);
      ctx.beginPath();
      ctx.arc(mx, modeY, 18, 0, Math.PI * 2);
      ctx.fillStyle = modeRef.current === i ? 'rgba(77,140,255,0.85)' : 'rgba(60,60,90,0.5)';
      ctx.fill();
      ctx.font = '16px sans-serif';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillStyle = '#fff';
      ctx.fillText(m, mx, modeY + 1);
    });
  }, [color]);

  useEffect(() => {
    draw();
  }, [draw]);

  // Interaction
  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;

    let dragging: 'sphere' | 'slider' | null = null;

    const getPos = (e: PointerEvent) => {
      const rect = canvas.getBoundingClientRect();
      return { x: e.clientX - rect.left, y: e.clientY - rect.top };
    };

    const onDown = (e: PointerEvent) => {
      const { x, y } = getPos(e);
      const w = canvas.clientWidth;
      const h = canvas.clientHeight;
      const cx = w / 2;
      const cy = h * 0.38;
      const r = Math.min(w, h) * 0.28;
      const sliderY = h * 0.72;
      const sliderL = w * 0.12;
      const sliderR = w * 0.88;

      if ((x - cx) ** 2 + (y - cy) ** 2 <= r * r) {
        dragging = 'sphere';
        updateSphere(x, y, cx, cy, r);
      } else if (Math.abs(y - sliderY) < 24 && x >= sliderL && x <= sliderR) {
        dragging = 'slider';
        updateHue(x, sliderL, sliderR);
      } else {
        // Mode buttons
        const modeY = h * 0.88;
        const spacing = w / 4;
        for (let i = 0; i < 3; i++) {
          const mx = spacing * (i + 1);
          if (Math.hypot(x - mx, y - modeY) < 22) {
            modeRef.current = i as 0 | 1 | 2;
            draw();
          }
        }
      }
    };

    const onMove = (e: PointerEvent) => {
      if (!dragging) return;
      const { x, y } = getPos(e);
      const w = canvas.clientWidth;
      const h = canvas.clientHeight;
      if (dragging === 'sphere') {
        const cx = w / 2;
        const cy = h * 0.38;
        const r = Math.min(w, h) * 0.28;
        updateSphere(x, y, cx, cy, r);
      } else {
        updateHue(x, w * 0.12, w * 0.88);
      }
    };

    const onUp = () => { dragging = null; };

    const updateHue = (x: number, l: number, r: number) => {
      const hue = Math.max(0, Math.min(1, (x - l) / (r - l)));
      onColorChange({ ...color, hue });
    };

    const updateSphere = (x: number, y: number, cx: number, cy: number, r: number) => {
      const dx = (x - cx) / r;
      const dy = (y - cy) / r;
      const len = Math.min(1, Math.hypot(dx, dy));
      const lx = dx;
      const ly = -dy;
      const lz = Math.sqrt(1 - len * len);
      onLightDirChange([lx, ly, lz]);

      const next = { ...color };
      if (modeRef.current === 0) next.ao = 0.35 + (1 - len) * 0.65;
      if (modeRef.current === 1) next.saturation = 0.25 + len * 0.75;
      if (modeRef.current === 2) next.emission = len * 1.3;
      onColorChange(next);
    };

    canvas.addEventListener('pointerdown', onDown);
    window.addEventListener('pointermove', onMove);
    window.addEventListener('pointerup', onUp);
    return () => {
      canvas.removeEventListener('pointerdown', onDown);
      window.removeEventListener('pointermove', onMove);
      window.removeEventListener('pointerup', onUp);
    };
  }, [color, onColorChange, onLightDirChange, draw]);

  return (
    <div className="color-studio glass">
      <div className="studio-title">Color Studio</div>
      <canvas ref={canvasRef} className="studio-canvas" />
    </div>
  );
}

function roundRect(
  ctx: CanvasRenderingContext2D,
  x: number, y: number, w: number, h: number, r: number
) {
  ctx.moveTo(x + r, y);
  ctx.arcTo(x + w, y, x + w, y + h, r);
  ctx.arcTo(x + w, y + h, x, y + h, r);
  ctx.arcTo(x, y + h, x, y, r);
  ctx.arcTo(x, y, x + w, y, r);
  ctx.closePath();
}
