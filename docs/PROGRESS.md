# Kesar Bandar — Autonomous Build Progress (`auto-build`)

**Current Phase:** Phase 3 Complete → Starting Phase 4 (More Vehicles)
**Branch:** `auto-build` (never push to `main`)

## Completed Phases (Headless Regression Passed)
- **Phase 1 (M0):** Project setup, folders, Android export, blank APK. (Phone-verified.)
- **Phase 2 (M1):** Grey-box Chawl Lane, Ravi controller, anti-clipping follow camera, multi-touch HUD. (Phone-verified.)
- **Phase 3:** Custom raycast vehicle system, Kaali-Peeli Taxi + Auto-Rickshaw (lighter, tippier, tighter turns), generalized nearest-vehicle enter/exit, driving HUD, 8/8 scripted course passes for both vehicles, `build/kesar-bandar-p03-debug.apk`.

## Untested on Phone (Pending User Verification at End)
- Phase 3: Taxi & Auto-Rickshaw touch driving feel, FPS, thermal/heat, audio quality, camera feel.

## Next Step
Phase 4: Build Motorcycle, Scooter, Truck, Local Bus, and Cycle Rickshaw using `RaycastVehicle` + per-vehicle `VehicleStats` Resources, and run scripted test course for every vehicle.
