import { useCallback, useState } from 'react';

export type ExportMode = 'normal' | 'timelapse';

/**
 * Record WebGL canvas to WebM.
 * Timelapse: longer capture wall-time with note that scene should speed up (caller sets flag).
 */
export function useVideoExport() {
  const [recording, setRecording] = useState(false);
  const [progress, setProgress] = useState(0);

  const exportWebM = useCallback(
    async (seconds = 5, mode: ExportMode = 'normal') => {
      const canvas = document.querySelector('canvas') as HTMLCanvasElement | null;
      if (!canvas) throw new Error('No canvas found');

      const duration = mode === 'timelapse' ? Math.max(seconds, 15) : seconds;
      const fps = mode === 'timelapse' ? 30 : 30;

      const stream = canvas.captureStream(fps);
      const mime = MediaRecorder.isTypeSupported('video/webm;codecs=vp9')
        ? 'video/webm;codecs=vp9'
        : 'video/webm';

      const recorder = new MediaRecorder(stream, {
        mimeType: mime,
        videoBitsPerSecond: mode === 'timelapse' ? 8_000_000 : 6_000_000,
      });

      const chunks: BlobPart[] = [];
      recorder.ondataavailable = (e) => {
        if (e.data.size) chunks.push(e.data);
      };

      setRecording(true);
      setProgress(0);
      const started = Date.now();
      const timer = setInterval(() => {
        setProgress(Math.min(1, (Date.now() - started) / (duration * 1000)));
      }, 100);

      await new Promise<void>((resolve) => {
        recorder.onstop = () => resolve();
        recorder.start();
        setTimeout(() => recorder.stop(), duration * 1000);
      });

      clearInterval(timer);
      setProgress(1);
      setRecording(false);

      const blob = new Blob(chunks, { type: mime });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `codewall-${mode}-${Date.now()}.webm`;
      a.click();
      URL.revokeObjectURL(url);
      return blob;
    },
    []
  );

  return { exportWebM, recording, progress };
}
