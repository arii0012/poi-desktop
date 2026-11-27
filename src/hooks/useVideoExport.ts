import { useCallback, useState } from 'react';

/**
 * Record the main WebGL canvas to WebM via MediaRecorder.
 */
export function useVideoExport() {
  const [recording, setRecording] = useState(false);
  const [progress, setProgress] = useState(0);

  const exportWebM = useCallback(async (seconds = 5) => {
    const canvas = document.querySelector('canvas');
    if (!canvas) throw new Error('No canvas found');

    const stream = (canvas as HTMLCanvasElement).captureStream(30);
    const mime = MediaRecorder.isTypeSupported('video/webm;codecs=vp9')
      ? 'video/webm;codecs=vp9'
      : 'video/webm';

    const recorder = new MediaRecorder(stream, {
      mimeType: mime,
      videoBitsPerSecond: 6_000_000,
    });

    const chunks: BlobPart[] = [];
    recorder.ondataavailable = (e) => {
      if (e.data.size) chunks.push(e.data);
    };

    setRecording(true);
    setProgress(0);

    const started = Date.now();
    const timer = setInterval(() => {
      const p = Math.min(1, (Date.now() - started) / (seconds * 1000));
      setProgress(p);
    }, 100);

    await new Promise<void>((resolve) => {
      recorder.onstop = () => resolve();
      recorder.start();
      setTimeout(() => recorder.stop(), seconds * 1000);
    });

    clearInterval(timer);
    setProgress(1);
    setRecording(false);

    const blob = new Blob(chunks, { type: mime });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `codewall-${Date.now()}.webm`;
    a.click();
    URL.revokeObjectURL(url);

    return blob;
  }, []);

  return { exportWebM, recording, progress };
}
