/** Soft vignette/dim so desktop icons stay readable over bright wallpapers */
export function DimOverlay({ enabled }: { enabled: boolean }) {
  if (!enabled) return null;
  return (
    <div
      style={{
        position: 'absolute',
        inset: 0,
        zIndex: 5,
        pointerEvents: 'none',
        background:
          'radial-gradient(ellipse at center, transparent 30%, rgba(0,0,0,0.35) 100%), rgba(0,0,0,0.12)',
      }}
    />
  );
}
