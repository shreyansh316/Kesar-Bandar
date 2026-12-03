---
name: ai-game-asset-pipeline
description: >-
  Zero-cost and AI-assisted asset generation pipeline for Kesar Bandar: procedural
  low-poly .glb 3D models via Python/trimesh or Godot CSG, AI 2D textures/posters
  via image-generator, and AI Hinglish dialogue/missions/audio via Gemini API.
---

# AI Game Asset Pipeline (Kesar Bandar)

Use this pipeline to build an AI-generated game without paid 3D credit bottlenecks (free alternative to Meshy, plus optional Meshy support if installed).

## 1. 3D Models (Free Low-Poly `.glb` Pipeline)
Instead of paid 3D APIs, generate clean, UV-mapped, low-poly `.glb` meshes using Python (`trimesh`, `numpy`, `pygltflib`) or Godot `CSG` / `SurfaceTool`:
- **Vehicles:** Kaali-peeli taxi, auto-rickshaw, Thunder motorcycle, painted truck, local bus, scooter, cycle rickshaw. Keep under 1,500–3,000 triangles per vehicle with separate wheel sub-meshes for rotation/steering.
- **Environment:** Chawl blocks with balconies/clotheslines, Market Gali stalls, Seafront promenade, Rajhans Talkies facade, street lamps, tea stalls.
- **Characters:** Stylized blocky/low-poly humanoid rigs (~800–1,500 triangles) with bold color-blocked materials.
- If the user installs the **Meshy** plugin or uses local open-weight Image-to-3D (e.g., TripoSR / Hunyuan3D), import `.glb` into `assets/models/` and decimate/re-export below 3k tris for mobile.

## 2. 2D Textures, Posters & Truck Art (`image-generator`)
- Use the `image-generator` subagent to create:
  - Hand-painted 1992 Bollywood-style fictional film posters for *Rajhans Talkies* and hoarding walls.
  - Colorful Indian truck art panels, shopkeeper signboards (fictional names only), and weathered chawl wall/tile textures.
  - Stylized UI icons (health, wanted stars, rupee counter, radio dial, weapon icons).
- Downscale/optimize generated PNGs to `512x512` (or `256x256` for props) via Python Pillow before placing in `assets/textures/`.

## 3. AI Missions, Hinglish Dialogue & Audio (`gemini-api-cli`)
- Use `gemini-api` (`gemini-api-cli` skill) to generate:
  - Structured mission JSON files in `data/missions/` matching `GAME_DESIGN.md` (Missions 1–8 + side activities).
  - Hinglish dialogue lines with English subtitles for Ravi, Salim, Meena, Pandit, Dattu Shetty, and Inspector Rathod.
  - Fictional 90s radio station chatter, TTS voiceovers, and ambient/music tracks (saved as `.ogg` for small APK size).

## 4. Attribution & Licensing
- Log every generated or downloaded asset in `CREDITS.md` with its generator/source, date, and license.
- Never use real-world brand names, film titles, songs, or politicians.
