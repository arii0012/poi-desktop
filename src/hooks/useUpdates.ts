import { useCallback, useState } from 'react';

const CURRENT = '1.0.0';
const REPO = 'arii0012/CodeWall-desktop'; // change to real repo

export function useUpdates() {
  const [status, setStatus] = useState<'idle' | 'checking' | 'latest' | 'update' | 'error'>('idle');
  const [latest, setLatest] = useState<string | null>(null);
  const [url, setUrl] = useState<string | null>(null);

  const check = useCallback(async () => {
    setStatus('checking');
    try {
      const res = await fetch(
        `https://api.github.com/repos/${REPO}/releases/latest`,
        { headers: { Accept: 'application/vnd.github+json' } }
      );
      if (!res.ok) throw new Error('fail');
      const json = await res.json();
      const tag = (json.tag_name || '').replace(/^v/, '');
      setLatest(tag);
      setUrl(json.html_url || null);
      setStatus(tag && tag !== CURRENT ? 'update' : 'latest');
    } catch {
      setStatus('error');
    }
  }, []);

  return { status, latest, url, check, current: CURRENT };
}
