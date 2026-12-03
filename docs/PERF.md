# Performance & Mobile Budget Log — Kesar Bandar (`docs/PERF.md`)

## Targets (from `GAME_DESIGN.md`)
- **Devices:** Budget Android (3–4 GB RAM), 30 FPS minimum.
- **APK Size:** < 300 MB (Phase 14 debug APK = ~27.3 MB).
- **Textures:** <= 512×512 px (verified 5/5 in `phase13_art_test.tscn`).
- **Renderer:** `Mobile` + ETC2/ASTC VRAM compression + distance chunk culling (`360 m`) + detail culling (`180 m`) + NPC/Traffic pooling caps (`12 / 20 / 30` NPCs, `6 / 8 / 12` traffic).

## Headless Soak & Memory Baseline
- Verified in `phase15_release_test.tscn`: 1,800 simulated ticks with zero errors and bounded static memory.

## Real-Phone Profiling (UNTESTED — Pending User Hardware Run)
| Device | RAM | Avg FPS | Frame Time (ms) | Notes |
|---|---|---|---|---|
| Phone 1 (Primary) | TBD | UNTESTED | UNTESTED | Run Phase 15 APK & read top-left debug overlay |
| Phone 2 | TBD | UNTESTED | UNTESTED | — |
| Phone 3 | TBD | UNTESTED | UNTESTED | — |
