---
name: godot4-android-gamedev
description: >-
  Godot 4.7.2 GDScript development, headless script/scene validation, mobile touch
  controls, 3D open-world systems, and Android APK export workflow for Kesar Bandar.
---

# Godot 4.7.2 & Android Game Development Skill

## 1. Local Engine & Headless Verification
- Engine path: `godot/Godot_v4.7.2-stable_win64_console.exe`
- Always validate GDScript syntax and project loading headlessly after major edits:
  ```powershell
  .\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --quit
  ```
- Export templates are at `%APPDATA%\Godot\export_templates\4.7.2.stable`.

## 2. Project Layout (from GAME_DESIGN.md)
- `project.godot` at workspace root (note `godot/.gdignore` keeps the binary folder out of Godot's resource scan).
- `assets/` — models (`.glb`), textures (`.png`, max 512x512 for mobile), audio (`.ogg`/`.wav`).
- `scenes/` — `player/`, `vehicles/`, `npcs/`, `ui/`, `world/`.
- `scripts/` — modular GDScript controllers, autoloads (`GameState`, `MissionManager`, `AudioManager`).
- `data/` — JSON/Resource files for missions, vehicles, radio tracks, and dialogue.

## 3. Budget Android Best Practices (30+ FPS, 3–4 GB RAM)
- Use `Compatibility` (`gl_compatibility`) or `Mobile` renderer in `project.godot` — prefer `Mobile` or `Compatibility` depending on target GPU stability; keep `gl_compatibility` as safe fallback for 3 GB RAM devices.
- Keep draw calls low: merge static grey-box/district geometry where possible, use `MultiMeshInstance3D` for repeated props (lamps, stalls, clotheslines, crowd/traffic).
- Textures: max `512x512` for world/vehicles, `1024x1024` only for packed atlases; enable VRAM compression (ETC2/ASTC for Android).
- Lighting: 1 directional sun/moon light with baked/simple shadows + distance fog to hide draw-distance pop-in.

## 4. Mobile Touch Controls Architecture
- Dedicated `CanvasLayer` HUD (`scenes/ui/mobile_hud.tscn`) with:
  - Left virtual joystick emitting a normalized `Vector2` movement vector.
  - Right-side touch-drag zone for camera orbit (ignoring button/joystick areas).
  - Large, thumb-friendly buttons (`Action/Enter`, `Jump`, `Attack/Shoot`, `Sprint`) + driving mode swap (`Steer Left/Right`, `Gas`, `Brake/Handbrake`, `Exit`).
- Support keyboard/mouse fallback on PC so every feature is testable in-editor on Windows.

## 5. Android APK Export Checklist
- Requires: Android SDK (`ANDROID_HOME` / `adb`) + JDK 17 + debug keystore (`keytool`).
- Configure `export_presets.cfg` with `Android` preset, `arm64-v8a` (and optionally `armeabi-v7a`), and touch screen emulation disabled on device.
