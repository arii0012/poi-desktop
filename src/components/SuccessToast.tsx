import { useEffect, useState } from 'react';
import './SuccessToast.css';

interface Props {
  message: string;
  sub?: string;
  onDone: () => void;
  duration?: number;
}

export function SuccessToast({ message, sub, onDone, duration = 3200 }: Props) {
  const [show, setShow] = useState(false);

  useEffect(() => {
    const t1 = setTimeout(() => setShow(true), 30);
    const t2 = setTimeout(() => {
      setShow(false);
      setTimeout(onDone, 400);
    }, duration);
    return () => {
      clearTimeout(t1);
      clearTimeout(t2);
    };
  }, [duration, onDone]);

  return (
    <div className={`success-toast ${show ? 'show' : ''}`}>
      <div className="success-icon">✓</div>
      <div className="success-body">
        <div className="success-msg">{message}</div>
        {sub && <div className="success-sub">{sub}</div>}
      </div>
    </div>
  );
}
