# poidester Native Preview — 2026-11-29

This preview contains the latest native C++ / Qt 6 desktop build from the `native-cpp-port` branch.

## Interface and themes
- Theme surfaces and accent colors now respond to the selected interface theme.
- The Liquid Glass selection state is synchronized with its theme preset.
- The Appearance Studio color section now uses a responsive HSV picker with manual HEX entry.
- Compact layouts use adaptive columns and minimum widths to reduce clipping.
- Long button and selector labels are elided inside their controls.

## Cards and 3D Studio
- Hovering a wallpaper card no longer flips it. The information control remains the explicit flip action.
- Procedural 3D models are centered using their full bounds.
- Model materials receive stronger neutral key lighting and a subtle emissive lift.
- The 3D renderer uses a lower-cost anti-aliasing path outside Ultra mode.
- The 3D viewport is hidden on pages that do not use it.
- A low-frame-rate fallback reduces voxel density and scene particle counts and pauses ambient motion.

## Preview limitations
- The low-FPS fallback is adaptive and should be evaluated on different GPUs and display resolutions.
- GitHub Actions verifies the Windows build, startup, Qt deployment, shader baker, portable archive, and installer. It does not replace interactive testing on a user's own Windows machine.
- Please report the GPU model, screen resolution, and observed FPS if the 3D preview remains slow.

## Packages
The GitHub pre-release attached to this tag contains:
- `poidester-Setup-x64.exe` — Windows installer.
- `poidester-Native-Windows-x64.zip` — portable Windows package.
