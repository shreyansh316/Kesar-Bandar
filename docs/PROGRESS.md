# Kesar Bandar — Autonomous Build Progress (`auto-build`)

**Current Phase:** Improvement Run — All Steps A–G Complete (Ready for `main` merge & `v1.0.0` release)
**Branch:** `auto-build` (never push to `main`)

## Completed Phases (Headless Regression Passed — 0 Errors, 0 Warnings)
- **Phase 1 (M0):** Project setup, folders, Android export, blank APK. (Phone-verified.)
- **Phase 2 (M1):** Grey-box Chawl Lane, Ravi controller, anti-clipping follow camera, multi-touch HUD. (Phone-verified.)
- **Phase 3:** Custom raycast vehicle system, Kaali-Peeli Taxi + Auto-Rickshaw, `build/kesar-bandar-p03-debug.apk`.
- **Phase 4:** Motorcycle, Scooter, Truck, Bus, Cycle Rickshaw (40/40 checks), `build/kesar-bandar-p04-debug.apk`.
- **Phase 5:** 1.5 km × 1.5 km Area 1 grey-box, 390-polygon NavMesh, distance chunk culling, `build/kesar-bandar-p05-debug.apk`.
- **Phase 6:** `NavigationAgent3D` pedestrians (7 states, pooling, quality caps 12/20/30), `build/kesar-bandar-p06-debug.apk`.
- **Phase 7:** Lane-path traffic (yielding, honking, pooling, anti-deadlock respawn), `build/kesar-bandar-p07-debug.apk`.
- **Phase 8:** Combat (Fists, Cricket Bat, Country Pistol, Sawed Shotgun, touch auto-aim assist), `build/kesar-bandar-p08-debug.apk`.
- **Phase 9:** 3-level wanted system, witnesses, foot & jeep police, LOS escape, busted/wasted penalty, `build/kesar-bandar-p09-debug.apk`.
- **Phase 10:** Data-driven `MissionManager` + Missions 1–3 + save/load, `build/kesar-bandar-p10-debug.apk`.
- **Phase 11:** `NamedCharacter` + `DialogueManager` (Hinglish + English subtitles) + `docs/VOICE.md`, `build/kesar-bandar-p11-debug.apk`.
- **Phase 12:** Missions 4–8 + side activities (Food Stall, Stunt Jump, Cricket, Taxi Run, Street Race) + QA skip, `build/kesar-bandar-p12-debug.apk`.
- **Phase 13:** Stylized 1992 Indian art pass (<=512px textures, truck art, hoardings, signboards, wires, tanks, puddles), `build/kesar-bandar-p13-debug.apk`.
- **Phase 14:** `AudioManager` (5 buses + fictional radio), `WeatherAtmosphere` (day/night + monsoon rain), `build/kesar-bandar-p14-debug.apk`.
- **Phase 15:** `GameMenus` (Pause/Settings: quality, subtitles, volume sliders), persistent save/load, [docs/PERF.md](docs/PERF.md), [docs/RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md), [KNOWN_WEAKNESSES.md](../KNOWN_WEAKNESSES.md), 10-min (36,000-tick) simulated soak pass (`33.25 MB -> 33.22 MB`, `0` orphans), `build/kesar-bandar-p15-debug.apk`.
- **Step A (Phone Test Tools):** Auto-benchmark mode, in-game vehicle tuning drawer, on-screen FPS/RAM/draw-call overlay, `build/kesar-bandar-stepA-debug.apk`.
- **Step B (Driving Feel & Controls):** Per-vehicle turning-circle & slide-recovery tuning, `Auto-Steer Assist`, 3 adversarial driving tests, `build/kesar-bandar-stepB-debug.apk`.
- **Step C (Visual Quality):** Articulated limbs + walk/idle animation for Ravi & pedestrians, taxi roof sign/windshield, district balconies/awnings/lamps/palms, Rajhans Talkies night marquee `OmniLight3D`, distinct Day/Evening/Night sky/fog, fixed ocean bleed (`x=-992`) and laundry solid materials, 15 Vulkan screenshots (`DrawCalls=87`, `Primitives=11012`), `build/kesar-bandar-stepC-debug.apk`.
- **Step D (Missions & Story):** Upgraded Missions 4–8 (`chase`, `wanted_pressure`, `survive`, `sabotage`), added Hinglish+English intro dialogue for all 8 missions (`data/dialogue/intro_dialogue.json`), `retry_from_checkpoint()`, bot playthrough + 3 adversarial tests (`step_d_missions_test.tscn`), `build/kesar-bandar-stepD-debug.apk`.
- **Step E (NPC & Character Polish):** Anti-clumping spawn validation in `PedestrianManager`, 8 shirt colors + `HAWKER` role + raised-arm panic reaction in `Pedestrian`, 5 distinct character presets & emotion animations in `NamedCharacter`, max-NPC (30) stress + 3 adversarial tests (`step_e_npc_test.tscn`), `build/kesar-bandar-stepE-debug.apk`.
- **Step F (Audio & Voice):** Per-vehicle engine pitch profiles, surface footsteps, randomized crash SFX, `audit_missing_voice_files()` reporting all 16 missing `voice_id` `.ogg` files in `docs/VOICE.md`, `step_f_audio_test.tscn` + 3 adversarial tests, `build/kesar-bandar-stepF-debug.apk`.
- **Step G (Release Preparation):** Configured `gradle_build/target_sdk="36"` (Android 16 API 36) with `platforms;android-36` + `build-tools;36.1.0`, built & verified signed test AAB `build/kesar-bandar-stepG-rc.aab` (27.13 MB) using temporary keystore (subsequently deleted, preset cleared), updated `docs/PLAY_STORE_CHECKLIST.md`, exported `build/kesar-bandar-stepG-debug.apk`.

## UNTESTED on Phone (Pending User Hardware Verification)
- **Touch Feel:** Vehicle steering/pedals, `WPN`/`MENU` button reachability, auto-aim cone feel.
- **FPS & Thermal/Heat:** Real-device 30+ FPS hold across Area 1 with traffic + pedestrians + rain on 3+ budget phones, plus 30-min real-phone soak & heat check.
- **Audio & Voice Quality:** Speaker/headphone balance across all 5 buses, radio/SFX mix, and future actor voiceovers.
- **Release AAB Signing:** External release keystore generation and Play Console AAB export (`docs/RELEASE_CHECKLIST.md`).
