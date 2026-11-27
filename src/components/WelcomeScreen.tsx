import { useState, useEffect } from 'react';
import './WelcomeScreen.css';

interface Props {
  onFinish: () => void;
}

const SLIDES = [
  {
    title: 'Welcome to CodeWall 3D',
    subtitle: 'Living wallpapers that feel alive',
    text: 'A cinematic 3D engine for your desktop — PBR materials, particles, black holes and more.',
    icon: '🌌',
  },
  {
    title: 'Color Studio',
    subtitle: 'Paint with light',
    text: 'Drag the sphere, pick hues with the rainbow slider, switch between Moon, Drop and Sun modes.',
    icon: '🎨',
  },
  {
    title: 'Make it yours',
    subtitle: 'One click to wallpaper',
    text: 'Tune cameras, effects and performance, then set the scene as your live desktop background.',
    icon: '✨',
  },
];

export function WelcomeScreen({ onFinish }: Props) {
  const [step, setStep] = useState(0);
  const [visible, setVisible] = useState(false);

  useEffect(() => {
    const t = setTimeout(() => setVisible(true), 80);
    return () => clearTimeout(t);
  }, []);

  const next = () => {
    if (step < SLIDES.length - 1) {
      setStep((s) => s + 1);
    } else {
      localStorage.setItem('codewall_welcomed', '1');
      setVisible(false);
      setTimeout(onFinish, 350);
    }
  };

  const skip = () => {
    localStorage.setItem('codewall_welcomed', '1');
    setVisible(false);
    setTimeout(onFinish, 350);
  };

  const slide = SLIDES[step];

  return (
    <div className={`welcome-root ${visible ? 'show' : ''}`}>
      <div className="welcome-bg" />
      <div className="welcome-card glass">
        <div className="welcome-icon">{slide.icon}</div>
        <h1 className="welcome-title">{slide.title}</h1>
        <p className="welcome-sub">{slide.subtitle}</p>
        <p className="welcome-text">{slide.text}</p>

        <div className="welcome-dots">
          {SLIDES.map((_, i) => (
            <span key={i} className={`dot ${i === step ? 'active' : ''}`} />
          ))}
        </div>

        <div className="welcome-actions">
          <button className="btn-ghost" onClick={skip}>
            Skip
          </button>
          <button className="btn-primary" onClick={next}>
            {step === SLIDES.length - 1 ? 'Enter Studio' : 'Next'}
          </button>
        </div>
      </div>
    </div>
  );
}
