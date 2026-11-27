import { useState, useEffect, useRef } from 'react';
import './Panel.css';

const DEFAULT_SHADER = `precision mediump float;
uniform float uTime;
uniform vec2 uResolution;
varying vec2 vUv;

void main() {
  vec2 uv = (vUv - 0.5) * vec2(uResolution.x / uResolution.y, 1.0);
  float d = length(uv);
  vec3 col = 0.5 + 0.5 * cos(uTime + uv.xyx + vec3(0, 2, 4));
  col *= smoothstep(0.8, 0.2, d);
  gl_FragColor = vec4(col, 1.0);
}
`;

interface Props {
  initialCode?: string;
  onApply: (code: string) => void;
  onClose: () => void;
}

export function ShaderEditor({ initialCode, onApply, onClose }: Props) {
  const [code, setCode] = useState(initialCode || DEFAULT_SHADER);
  const [error, setError] = useState<string | null>(null);
  const canvasRef = useRef<HTMLCanvasElement>(null);
  const rafRef = useRef(0);
  const glRef = useRef<WebGLRenderingContext | null>(null);
  const progRef = useRef<WebGLProgram | null>(null);
  const startRef = useRef(performance.now());

  const compile = (src: string) => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const gl = glRef.current || canvas.getContext('webgl');
    if (!gl) {
      setError('WebGL not available');
      return;
    }
    glRef.current = gl;

    const vs = gl.createShader(gl.VERTEX_SHADER)!;
    gl.shaderSource(
      vs,
      `attribute vec2 aPos; varying vec2 vUv;
       void main(){ vUv = aPos * 0.5 + 0.5; gl_Position = vec4(aPos,0.0,1.0); }`
    );
    gl.compileShader(vs);

    const fs = gl.createShader(gl.FRAGMENT_SHADER)!;
    gl.shaderSource(fs, src);
    gl.compileShader(fs);
    if (!gl.getShaderParameter(fs, gl.COMPILE_STATUS)) {
      setError(gl.getShaderInfoLog(fs) || 'Compile error');
      return;
    }
    setError(null);

    const prog = gl.createProgram()!;
    gl.attachShader(prog, vs);
    gl.attachShader(prog, fs);
    gl.linkProgram(prog);
    progRef.current = prog;

    const buf = gl.createBuffer();
    gl.bindBuffer(gl.ARRAY_BUFFER, buf);
    gl.bufferData(
      gl.ARRAY_BUFFER,
      new Float32Array([-1, -1, 1, -1, -1, 1, -1, 1, 1, -1, 1, 1]),
      gl.STATIC_DRAW
    );
  };

  useEffect(() => {
    compile(code);
    const canvas = canvasRef.current;
    if (!canvas) return;

    const loop = () => {
      rafRef.current = requestAnimationFrame(loop);
      const gl = glRef.current;
      const prog = progRef.current;
      if (!gl || !prog) return;

      const w = canvas.clientWidth;
      const h = canvas.clientHeight;
      if (canvas.width !== w || canvas.height !== h) {
        canvas.width = w;
        canvas.height = h;
        gl.viewport(0, 0, w, h);
      }

      gl.useProgram(prog);
      const aPos = gl.getAttribLocation(prog, 'aPos');
      gl.enableVertexAttribArray(aPos);
      gl.vertexAttribPointer(aPos, 2, gl.FLOAT, false, 0, 0);

      const t = (performance.now() - startRef.current) / 1000;
      const uTime = gl.getUniformLocation(prog, 'uTime');
      const uRes = gl.getUniformLocation(prog, 'uResolution');
      if (uTime) gl.uniform1f(uTime, t);
      if (uRes) gl.uniform2f(uRes, w, h);

      gl.drawArrays(gl.TRIANGLES, 0, 6);
    };
    loop();
    return () => cancelAnimationFrame(rafRef.current);
  }, [code]);

  return (
    <div className="panel-overlay" onClick={onClose}>
      <div className="panel glass shader-panel" onClick={(e) => e.stopPropagation()}>
        <div className="panel-header">
          <h2>Shader Editor</h2>
          <button className="panel-x" onClick={onClose}>×</button>
        </div>

        <div className="shader-layout">
          <textarea
            className="shader-code"
            value={code}
            onChange={(e) => setCode(e.target.value)}
            spellCheck={false}
          />
          <div className="shader-preview-wrap">
            <canvas ref={canvasRef} className="shader-preview" />
            {error && <div className="shader-error">{error}</div>}
          </div>
        </div>

        <div className="panel-row end">
          <button className="btn-ghost sm" onClick={() => setCode(DEFAULT_SHADER)}>
            Reset
          </button>
          <button
            className="btn-primary sm"
            onClick={() => {
              compile(code);
              if (!error) onApply(code);
            }}
          >
            Apply to scene
          </button>
        </div>
      </div>
    </div>
  );
}
