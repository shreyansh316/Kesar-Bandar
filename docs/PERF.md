# Performance & Mobile Budget Log — Kesar Bandar (`docs/PERF.md`)

## Targets (from `GAME_DESIGN.md`)
- **Devices:** Budget Android (3–4 GB RAM), 30 FPS minimum.
- **APK Size:** < 300 MB (Phase 14 debug APK = ~27.3 MB).
- **Textures:** <= 512×512 px (verified 5/5 in `phase13_art_test.tscn`).
- **Renderer:** `Mobile` + ETC2/ASTC VRAM compression + distance chunk culling (`360 m`) + detail culling (`180 m`) + NPC/Traffic pooling caps (`12 / 20 / 30` NPCs, `6 / 8 / 12` traffic).

## Headless Soak & Memory Baseline
- Verified in `phase15_release_test.tscn`: **10 minutes (36,000 ticks, `dt = 1/60s`)** of simulated game time with `Area1District`, `PedestrianManager` (20 NPCs), `TrafficManager` (8 vehicles), and `WantedManager` (police spawn/clear cycles) active:
  - **Start:** `33.25 MB` static memory, `2,342` objects, `517` nodes, `0` orphans.
  - **End:** `33.22 MB` static memory (`-0.027 MB` delta), `2,358` objects (`+16` delta), `517` nodes, `0` orphans.

## Real-Phone Profiling (UNTESTED — Pending User Hardware Run)
| Device | RAM | Avg FPS | Frame Time (ms) | Notes |
|---|---|---|---|---|
| Phone 1 (Primary) | TBD | UNTESTED | UNTESTED | Run Phase 15 APK & read top-left debug overlay |
| Phone 2 | TBD | UNTESTED | UNTESTED | — |
| Phone 3 | TBD | UNTESTED | UNTESTED | — |
