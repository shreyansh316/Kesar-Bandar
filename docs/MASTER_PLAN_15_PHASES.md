# KESAR BANDAR — 15-PHASE MASTER PLAN

This file extends `GAME_DESIGN.md`. If they conflict, `GAME_DESIGN.md` wins on design and this file wins on process.

---

## A. CURRENT STATE

- Phase 1 (M0 blank APK) and Phase 2 (M1 controls) are done and verified on phone.
- Phase 3 (taxi) is built and tested headless; awaiting phone verification before auto-rickshaw.
- Repo: private GitHub repository `Kesar-Bandar`, branch `main`.

## B. HOW WORK FLOWS (STRICT)

1. **Inside a phase:** break the work into small tasks. For each task: implement, run headless checks, fix every error and warning, update docs, commit.
2. **Phase gate:** when the phase's checklist is complete, do all of this and then STOP:
   - Run the full regression: main scene headless, every earlier test scene, and report the output.
   - Export a debug APK named `kesar-bandar-pXX-<name>-debug.apk` and report its path and size.
   - Give an exact numbered on-phone checklist for that phase.
   - Update `TODO.md`, `BUGS.md`, `docs/SYSTEMS.md`, `CREDITS.md`.
   - Commit with the message `Phase XX: <name> (awaiting phone verification)`.
3. **User replies with PASS or a list of problems.** Only after PASS does work start on the next phase. If problems are reported, fix them, add each to `BUGS.md` with a reproduction test, rebuild, and give a new checklist.
4. **Never self-verify a phase.** Only the user can verify on the phone.
5. **If silent,** do not start the next phase. Only improve tests, docs, and code cleanup for the current phase.

## C. GITHUB RULES

- After PASS, commit `Phase XX verified on phone` and run `git push` to `origin main`. Report commit hash and push output.
- Never force-push. Never rewrite history. Never push if the working tree has failing tests.
- Before each push run `git status` and `git ls-files` and confirm none of these are tracked: `*.apk`, `*.aab`, `*.keystore`, `build/`, `godot/*.exe`, `.godot/`, or any file with a password, token, or API key.
- Repository must stay private.
- Tag each verified phase: `git tag phase-XX-verified` and push the tag.

## D. THE 15 PHASES

- **Phase 1 — Project setup (DONE):** Godot project, folders, Android export, blank APK.
- **Phase 2 — Core controls (DONE):** Player controller, follow camera, multi-touch joystick and buttons.
- **Phase 3 — Vehicle system, taxi & auto-rickshaw:** Raycast vehicle, enter/exit, chase camera, driving HUD, test course; then auto-rickshaw using shared code and different data.
- **Phase 4 — More vehicles:** Motorcycle, scooter, truck, local bus, cycle rickshaw. Each has its own `VehicleStats` and passes the scripted course.
- **Phase 5 — World Area 1 grey-box:** Full 1.5 km × 1.5 km district (Chawl Lane, Market Gali, Seafront, Station Road, Rajhans Talkies), baked navmesh, clean collision, streaming/culling for 30 FPS.
- **Phase 6 — Pedestrians:** `NavigationAgent3D` state machine, varied behaviors, crash/gunfire reactions, pooling, distance spawning, quality cap.
- **Phase 7 — Traffic:** Lane-path traffic, intersections, yielding, honking, pooling, stuck-detection & respawn.
- **Phase 8 — Combat:** Melee + guns, touch auto-aim assist, hit reactions, health/damage, weapon switching, ammo.
- **Phase 9 — Police and wanted system:** 3 wanted levels, witnesses, foot/vehicle police, pursuit & escape rules, busted/wasted flow.
- **Phase 10 — Mission system:** Data-driven missions, markers, objectives, timers, checkpoints, fail/retry, rewards, save state, missions 1–3.
- **Phase 11 — Characters, dialogue and voice:** Named characters, dialogue system, Hinglish + English subtitles, placeholder TTS marked in `docs/VOICE.md`.
- **Phase 12 — Missions 4-8 and side activities:** Remaining story missions + taxi runs, street races, stunt jumps, cricket mini-game, food stalls.
- **Phase 13 — Art pass (Indian look):** Stylized low-poly Indian look, textures, signboards, film hoardings, truck art, clotheslines, wires, monsoon puddles, `CREDITS.md` licenses.
- **Phase 14 — Audio, weather and atmosphere:** Layered ambient audio, positional SFX, music/radio, audio buses, day/night cycle, rain/monsoon.
- **Phase 15 — Menus, save, optimization and release:** Main menu, pause, settings, persistent save/load, 3+ phone perf pass, 30+ min soak test, release-signed AAB.
