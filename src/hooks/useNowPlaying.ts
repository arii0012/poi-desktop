import { useEffect, useState } from 'react';

export interface NowPlaying {
  title: string;
  artist: string;
  playing: boolean;
}

/**
 * Best-effort now playing.
 * Electron main can push SMTC via powershell; renderer also listens to Media Session.
 */
export function useNowPlaying(enabled: boolean) {
  const [track, setTrack] = useState<NowPlaying | null>(null);

  useEffect(() => {
    if (!enabled) {
      setTrack(null);
      return;
    }

    const api = (window as any).codewall;
    let alive = true;

    const poll = async () => {
      try {
        if (api?.getNowPlaying) {
          const data = await api.getNowPlaying();
          if (alive && data) setTrack(data);
        }
      } catch {
        /* ignore */
      }
    };

    poll();
    const t = setInterval(poll, 3000);
    return () => {
      alive = false;
      clearInterval(t);
    };
  }, [enabled]);

  return track;
}
