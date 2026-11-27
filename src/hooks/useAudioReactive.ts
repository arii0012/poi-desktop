import { useEffect, useRef, useState, useCallback } from 'react';

export interface AudioLevels {
  bass: number;
  mid: number;
  high: number;
  average: number;
}

const EMPTY: AudioLevels = { bass: 0, mid: 0, high: 0, average: 0 };

/**
 * Audio reactivity.
 * Uses microphone by default (works with system sound if stereo mix / cable is enabled).
 * For Spotify / Yandex Music: enable "Stereo Mix" on Windows or use virtual cable.
 */
export function useAudioReactive(enabled: boolean) {
  const [levels, setLevels] = useState<AudioLevels>(EMPTY);
  const [active, setActive] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const ctxRef = useRef<AudioContext | null>(null);
  const analyserRef = useRef<AnalyserNode | null>(null);
  const rafRef = useRef(0);
  const dataRef = useRef<Uint8Array | null>(null);

  const stop = useCallback(() => {
    cancelAnimationFrame(rafRef.current);
    ctxRef.current?.close().catch(() => {});
    ctxRef.current = null;
    analyserRef.current = null;
    setActive(false);
    setLevels(EMPTY);
  }, []);

  const start = useCallback(async () => {
    try {
      setError(null);
      const stream = await navigator.mediaDevices.getUserMedia({
        audio: {
          echoCancellation: false,
          noiseSuppression: false,
          autoGainControl: false,
        },
      });

      const ctx = new AudioContext();
      const source = ctx.createMediaStreamSource(stream);
      const analyser = ctx.createAnalyser();
      analyser.fftSize = 512;
      analyser.smoothingTimeConstant = 0.75;
      source.connect(analyser);

      ctxRef.current = ctx;
      analyserRef.current = analyser;
      dataRef.current = new Uint8Array(analyser.frequencyBinCount);
      setActive(true);

      const tick = () => {
        rafRef.current = requestAnimationFrame(tick);
        const a = analyserRef.current;
        const data = dataRef.current;
        if (!a || !data) return;

        a.getByteFrequencyData(data as Uint8Array<ArrayBuffer>);
        const n = data.length;
        let bass = 0, mid = 0, high = 0;
        const bEnd = Math.floor(n * 0.08);
        const mEnd = Math.floor(n * 0.4);

        for (let i = 0; i < n; i++) {
          const v = data[i] / 255;
          if (i < bEnd) bass += v;
          else if (i < mEnd) mid += v;
          else high += v;
        }
        bass /= Math.max(bEnd, 1);
        mid /= Math.max(mEnd - bEnd, 1);
        high /= Math.max(n - mEnd, 1);
        const average = (bass + mid + high) / 3;

        setLevels({
          bass: Math.min(1, bass * 1.8),
          mid: Math.min(1, mid * 1.5),
          high: Math.min(1, high * 1.4),
          average,
        });
      };
      tick();
    } catch (e) {
      setError('Microphone access denied. Enable Stereo Mix for system audio.');
      setActive(false);
    }
  }, []);

  useEffect(() => {
    if (enabled) start();
    else stop();
    return stop;
  }, [enabled, start, stop]);

  return { levels, active, error, start, stop };
}
