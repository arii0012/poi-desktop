import { useEffect, useState } from 'react';
import type { AudioLevels } from '../hooks/useAudioReactive';
import './OverlayWidgets.css';

interface Props {
  showClock: boolean;
  showDate: boolean;
  showMusic: boolean;
  showFps: boolean;
  audio: AudioLevels;
  audioActive: boolean;
  nowPlaying?: { title: string; artist: string } | null;
}

export function OverlayWidgets({
  showClock,
  showDate,
  showMusic,
  showFps,
  audio,
  audioActive,
  nowPlaying,
}: Props) {
  const [now, setNow] = useState(new Date());
  const [fps, setFps] = useState(0);

  useEffect(() => {
    const t = setInterval(() => setNow(new Date()), 1000);
    return () => clearInterval(t);
  }, []);

  useEffect(() => {
    let frames = 0;
    let last = performance.now();
    let raf = 0;
    const loop = (t: number) => {
      frames++;
      if (t - last >= 1000) {
        setFps(frames);
        frames = 0;
        last = t;
      }
      raf = requestAnimationFrame(loop);
    };
    raf = requestAnimationFrame(loop);
    return () => cancelAnimationFrame(raf);
  }, []);

  const time = now.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
  const date = now.toLocaleDateString([], {
    weekday: 'short',
    day: 'numeric',
    month: 'short',
  });

  return (
    <div className="overlay-widgets">
      {(showClock || showDate) && (
        <div className="widget glass clock-widget">
          {showClock && <div className="clock-time">{time}</div>}
          {showDate && <div className="clock-date">{date}</div>}
        </div>
      )}

      {showMusic && (
        <div className="widget glass music-widget">
          <div className="music-label">
            {audioActive ? 'Audio Reactive' : 'Audio Off'}
          </div>
          <div className="music-bars">
            <span style={{ height: `${8 + audio.bass * 28}px` }} />
            <span style={{ height: `${8 + audio.mid * 28}px` }} />
            <span style={{ height: `${8 + audio.high * 28}px` }} />
            <span style={{ height: `${8 + audio.average * 28}px` }} />
            <span style={{ height: `${8 + audio.bass * 20}px` }} />
          </div>
        </div>
      )}

      {nowPlaying && (
        <div className="widget glass music-widget">
          <div className="music-label">Now Playing</div>
          <div className="clock-date" style={{ fontSize: 13, color: 'var(--text)' }}>
            {nowPlaying.artist ? `${nowPlaying.artist} — ` : ''}{nowPlaying.title}
          </div>
        </div>
      )}

      {showFps && (
        <div className="widget glass fps-widget">
          {fps} FPS
        </div>
      )}
    </div>
  );
}
