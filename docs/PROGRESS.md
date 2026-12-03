# Kesar Bandar — Autonomous Build Progress (`auto-build`)

**Current Phase:** Phase 5 Complete → Starting Phase 6 (Pedestrians)
**Branch:** `auto-build` (never push to `main`)

## Completed Phases (Headless Regression Passed)
- **Phase 1 (M0):** Project setup, folders, Android export, blank APK. (Phone-verified.)
- **Phase 2 (M1):** Grey-box Chawl Lane, Ravi controller, anti-clipping follow camera, multi-touch HUD. (Phone-verified.)
- **Phase 3:** Custom raycast vehicle system, Kaali-Peeli Taxi + Auto-Rickshaw, `build/kesar-bandar-p03-debug.apk`.
- **Phase 4:** Motorcycle, Scooter, Truck, Bus, Cycle Rickshaw (40/40 checks), `build/kesar-bandar-p04-debug.apk`.
- **Phase 5:** 1.5 km × 1.5 km Area 1 grey-box (Chawl Lane, Market Gali, Seafront, Station Road, Rajhans Talkies), 390-polygon NavMesh, distance chunk culling, `build/kesar-bandar-p05-debug.apk`.

## Untested on Phone (Pending User Verification at End)
- Phase 3–5: Vehicle feel across all 7 types, Area 1 30 FPS hold with chunk culling, thermal/heat.

## Next Step
Phase 6: `NavigationAgent3D` pedestrian state machine, varied behaviors, crash/gunfire reactions, pooling, distance spawning, quality-based cap.
