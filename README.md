# THE LOST FAMILY — Browser Edition

**Play:** https://its-webdevelop.github.io/THE-LOST-FAMILY/

A first-person 3D psychological horror prototype. Chapter I takes place in an abandoned village at night.

## Browser game

Open the Play link in a modern desktop or mobile browser. An internet connection is required to load Three.js and its optional rendering modules.

### Controls

- **W A S D** — move
- **Mouse** — look around
- **E** — interact / collect clues
- **F** — flashlight
- **Shift** — run
- **Esc** — pause
- **Touchscreen** — left joystick, drag to look, on-screen buttons

## Rendering features

- Procedural geometry and instanced vegetation.
- Procedurally generated albedo, tangent-space normal, roughness and ambient-occlusion textures.
- PBR materials, Fresnel rim lighting and foliage transmission/sheen.
- Atmospheric night-sky shader, procedural cloud dome, distance fog and GPU-driven dust/mist particles.
- Soft directional shadow maps and low-cost ambient bounce lighting.
- Reflective water surface with animated caustic shader.
- Optional desktop SSAO, screen-space reflections and motion trails; bloom and cinematic color grading.
- Blender GLB/glTF loader hook for future custom models.

The browser renderer uses low-cost approximations where full real-time effects are too expensive or unavailable in WebGL. Bounce lighting approximates global illumination; foliage transmission/sheen approximates subsurface scattering; clouds and mist are shader/particle effects, not full ray-marched volumetrics. The Blender model-loading guide is in [assets/blender/README.md](assets/blender/README.md).

## Project files

- `index.html` — complete browser game in one file.
- `assets/blender/README.md` — Blender-to-GLB workflow.
- `.github/workflows/deploy-pages.yml` — deploys the browser game to GitHub Pages.
- `.github/workflows/validate-browser.yml` — checks browser JavaScript syntax.


## Native Godot rebuild

A separate native-engine implementation is being developed on the `godot-rebuild` branch. The original browser project on `main` is preserved. The new branch contains a Godot 4 project with physics-based first-person movement, a flashlight, interactable clues, an atmospheric village blockout, and an enemy patrol/chase foundation. This is an early playable foundation, not yet the finished three-chapter release.
