# Systems Documentation — Kesar Bandar

## 1. Main Scene (`scenes/main.tscn`, `scripts/main.gd`)
- **What it does:** Instantiates `ChawlLane`, `Ravi`, `FollowCamera`, and `MobileHUD`, wiring touch/keyboard signals and passing camera yaw to Ravi each physics tick.
- **How to use:** Set as `run/main_scene` in `project.godot`.
- **Known limits:** Currently loads Chawl Lane directly; area streaming/loading comes in later milestones.

## 2. Mobile HUD & Multi-Touch Controls (`scenes/ui/mobile_hud.tscn`, `scripts/ui/mobile_hud.gd`, `scripts/ui/virtual_joystick.gd`, `scripts/ui/touch_button.gd`)
- **What it does:** Provides a bottom-left `VirtualJoystick` (with `dead_zone = 0.15` and smooth rescaling), right-side camera look-drag (`_unhandled_input`), four thumb-sized `TouchButton` controls (`JUMP`, `RUN`, `ACT`, `ATK`), and a debug-only `FPS | Frame ms` overlay.
- **How to use:** Each control tracks its own `event.index` (`_touch_index`) and resets on finger release, visibility change, window focus loss, or app pause so touches cannot get stuck.
- **Known limits:** Button positions are fixed in landscape for M1; custom layout/repositioning comes later.

## 3. Third-Person Ravi Controller (`scenes/player/ravi.tscn`, `scripts/player/ravi.gd`)
- **What it does:** `CharacterBody3D` (layer 2, mask 1) with camera-relative walk/sprint, smooth acceleration/deceleration (`move_toward`), jump, gravity, and smooth facing rotation. Includes WASD/Shift/Space fallback for PC testing.
- **How to use:** Call `set_move_input()`, `set_sprint()`, `request_jump()`, and `set_camera_yaw()`.
- **Known limits:** Uses grey-box primitive meshes and tween pulse feedback for Action/Attack; full character rig and combat hitboxes come in M3+.

## 4. Anti-Clipping Follow Camera (`scenes/player/follow_camera.tscn`, `scripts/player/follow_camera.gd`)
- **What it does:** Smoothly follows Ravi's pivot and rotates via `apply_look_delta()`. Uses a `SpringArm3D` (mask 1, `SphereShape3D` radius 0.25) so the camera pulls in instead of clipping through walls or chawl balconies.
- **How to use:** Call `set_target(node)` and `apply_look_delta(delta)`.
- **Known limits:** Fixed `spring_length = 4.6` for on-foot M1; vehicle camera zoom/toggle will be added in M2.

## 5. Grey-Box Chawl Lane (`scenes/world/chawl_lane.tscn`)
- **What it does:** Playable M1 grey-box street with asphalt road, raised sidewalks, 4 multi-story chawl blocks with overhanging balconies, boundary walls, coastal sky, and distance fog.
- **How to use:** Place player at `ChawlLane/SpawnPoint`.
- **Known limits:** Grey-box primitives only; Area 1 art pass happens in M5.

## 6. Custom Raycast Vehicle & Taxi (`scripts/vehicles/raycast_vehicle.gd`, `scripts/vehicles/vehicle_stats.gd`, `scenes/vehicles/taxi.tscn`, `data/vehicles/taxi_stats.tres`)
- **What it does:** `RigidBody3D` + 4 `RayCast3D` spring suspension with anti-roll bar, custom low Center of Mass, rest-sleep damping, arcade lateral grip & handbrake slide, overturned auto-righting, safe `PhysicsShapeQueryParameters3D` exit placement, and 3D engine/skid/crash/horn audio.
- **How to use:** Assign a `VehicleStats` Resource; call `set_occupied()`, `set_driving_inputs()`, `honk()`, and `find_safe_exit_position()`.
- **Known limits:** Uses grey-box primitive chassis/wheels; auto-rickshaw and other vehicles will be cloned from this after taxi phone verification.

## 7. Scripted Taxi Test Course (`scenes/tests/taxi_test_course.tscn`, `scripts/tests/taxi_test_course.gd`)
- **What it does:** Automated 8-stage physics & gameplay test (rest stability, straight acceleration, tight turn + handbrake, 0.2m curb hit, ramp jump/landing, wall crash signal, overturned auto-right, safe exit near wall).
- **How to use:** Run headless: `.\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://scenes/tests/taxi_test_course.tscn`.
- **Known limits:** Tests physics/audio signals headlessly; touch UI and chase camera feel are verified on phone.

## 8. Area 1 District Grey-Box (`scenes/world/area1_district.tscn`, `scripts/world/area1_district.gd`)
- **What it does:** 1.5 km × 1.5 km bounded district containing Chawl Lane, Market Gali, Seafront (with ocean + hoarding + ramp), Station Road (with animated local train), and Rajhans Talkies. Bakes a 390-polygon `NavigationMesh` around static colliders and toggles distant district chunk visibility (`chunk_active_radius = 360m`) + `visibility_range_end = 180m` for mobile 30+ FPS.
- **How to use:** Call `get_spawn_point()`, `get_district_markers()`, and `set_focus_target(node)`.
- **Known limits:** Grey-box geometry; Indian art pass happens in Phase 13.

## 9. Pedestrians & Pooling (`scenes/npcs/pedestrian.tscn`, `scripts/npcs/pedestrian.gd`, `scripts/npcs/pedestrian_manager.gd`)
- **What it does:** `NavigationAgent3D` pedestrians with 7 states (`IDLE`, `WALK`, `RUN`, `REACT`, `TALK`, `FLEE`, `DEAD`), 4 behavior roles (`STROLLER`, `CHAI_STALL`, `BARGAINING`, `CHATTING_PAIR`), stuck-detection recovery, crash/gunfire threat reactions, and distance-based pooling capped by quality (`12` / `20` / `30`).
- **How to use:** Add `PedestrianManager` to the world, call `set_focus_target(node)`, `set_quality_cap()`, and `notify_threat(pos)`.
- **Known limits:** Uses color-varied low-poly grey-box capsules/boxes; character art & animations are upgraded in Phases 11 & 13.

## 10. Traffic System (`scenes/vehicles/traffic_vehicle.tscn`, `scripts/vehicles/traffic_vehicle.gd`, `scripts/vehicles/traffic_manager.gd`)
- **What it does:** Pooled `TrafficVehicle`s following Area 1 lane loops, using `FrontSensor` (`RayCast3D`) to yield/stop for obstacles and honk (`horn_beep.wav`), with a `4.5s` stuck-detection respawn rule to prevent deadlocks.
- **How to use:** Add `TrafficManager` to the world and call `set_focus_target(node)`.
- **Known limits:** Uses simplified `CharacterBody3D` movement for low CPU cost on budget phones; player vehicles remain full `RaycastVehicle`s.

## 11. Combat & Weapons (`scripts/combat/weapon_data.gd`, `data/weapons/*.tres`, `scripts/player/ravi.gd`)
- **What it does:** `WeaponData` Resource-driven inventory (`Fists`, `Cricket Bat`, `Country Pistol`, `Sawed Shotgun`), touch auto-aim assist (`60°` forward/camera cone), ammo tracking, `gunfire_fired` threat alerts, `WPN` HUD button, and Ravi health/death/respawn flow.
- **How to use:** Tap `WPN` to cycle weapons, `ATK` to attack/shoot; call `take_damage()` / `heal()` / `respawn()`.
- **Known limits:** Uses instant hitscan/cone auto-aim without projectile tracers yet.

## 12. Police & Wanted System (`scripts/autoload/game_state.gd`, `scripts/police/wanted_manager.gd`, `scenes/npcs/police_unit.tscn`)
- **What it does:** `GameState` tracks `money` and `wanted_level` (0–3). `WantedManager` requires living witnesses (`witness_count > 0`) to raise wanted level, spawns foot officers and police jeeps, uses `RayCast3D` LOS (non-cheating) for pursuit and escape timers (2x faster on hidden vehicle swap), and enforces busted/wasted money penalties + respawn.
- **How to use:** Call `wanted_mgr.report_crime(witnesses, severity)` and `wanted_mgr.notify_vehicle_changed()`.
- **Known limits:** Police jeeps use `CharacterBody3D` + NavMesh rather than full `RaycastVehicle` to avoid getting stuck in alleys.

## 13. Mission System (`scripts/missions/mission_manager.gd`, `data/missions/missions.json`)
- **What it does:** Loads JSON missions with start markers, multi-step reach objectives, optional countdown timers, fail/retry, rewards, QA skip, and persistent `user://kesar_bandar_save.json` via `GameState`.
- **How to use:** Tap `ACT` near a start beacon (or call `start_mission(id)`).
- **Known limits:** Currently supports coordinate-reach and timed driving objectives; custom combat/chase triggers are added in Phase 12.

## 14. Characters & Dialogue (`scenes/npcs/named_character.tscn`, `scripts/ui/dialogue_manager.gd`, `data/dialogue/intro_dialogue.json`, `docs/VOICE.md`)
- **What it does:** `NamedCharacter` with distinct outfit/scarf colors and idle/talk head-bob animation; `DialogueManager` renders Hinglish text + English subtitles, emotion tags, and optional `res://assets/audio/voice/<voice_id>.ogg` playback.
- **How to use:** Call `dialogue_mgr.play_sequence("m01_intro")` and tap `ACT` to advance.
- **Known limits:** No TTS shipped yet; see `docs/VOICE.md` for actor swap-in workflow.

## 15. Side Activities (`scripts/world/side_activities.gd`, `data/missions/missions.json`)
- **What it does:** Adds Food Stall health restoration (`₹25` -> `+40 HP`), Seafront Stunt Jump bonus (`₹150`), Cricket timing mini-game (`₹50`), and data-driven Taxi Run & Street Race side missions, plus `skip_active_mission()` for QA.
- **How to use:** Tap `ACT` at the Chawl Tea Stall to eat, hit the Seafront ramp at >12 m/s, or start side missions from `MissionManager`.
- **Known limits:** Cricket mini-game exposes `play_cricket_swing(accuracy)` for UI/mission integration.

## 16. Audio, Radio & Weather (`scripts/autoload/audio_manager.gd`, `scripts/world/weather_atmosphere.gd`)
- **What it does:** `AudioManager` sets up `Master`, `Music`, `SFX`, `Voice`, and `Ambient` buses, cycles fictional radio stations (`Kesar FM 92.4`, `Bandar Retro 101`), and layers city/rain loops. `WeatherAtmosphere` drives the 24h day/night light/fog cycle and 140-particle monsoon rain.
- **How to use:** Call `AudioManager.set_bus_volume(bus, val)`, `AudioManager.cycle_radio_station()`, and `weather.set_rain(bool)`.
- **Known limits:** Uses procedural `.wav` loops; final 90s Hindi-inspired music & voiceovers will be swapped in later.

## 17. Menus, Settings & Persistence (`scripts/ui/game_menus.gd`, `data/locale/strings_en.json`, `docs/PERF.md`, `docs/RELEASE_CHECKLIST.md`)
- **What it does:** Pause/Settings overlay (`MENU` button) with Quality (`Low/Med/High`), Subtitles toggle, Master/Music/SFX volume sliders, New Game reset, and automatic persistent save/load on pause/close (`user://kesar_bandar_save.json`).
- **How to use:** Tap `MENU` in top-right of `MobileHUD` to pause and adjust settings.
- **Known limits:** English UI strings only (`strings_en.json`); release AAB requires user's external release keystore.

## 18. Phone Test Tools (`scripts/tools/benchmark_runner.gd`, `scripts/tools/bug_note_logger.gd`, `scripts/ui/game_menus.gd`)
- **What it does:** Adds 5-district `BenchmarkRunner` (Avg FPS, 1% Low FPS, Worst Frame ms, Static Mem, Device/RAM/GPU/Renderer/Quality info, saved to `user://benchmark_result.txt` + on-screen summary), debug-only `BUG` note button (`user://bug_notes.txt`), and debug-only live `VehicleStats` tuning sliders.
- **How to use:** Tap `MENU` → `RUN 5-DISTRICT BENCHMARK` or `VEHICLE TUNING (DEBUG)`; tap `BUG` in top-right HUD to log position/vehicle/mission/FPS.
- **Known limits:** Live tuning edits in-memory `VehicleStats` for the current session; benchmark flies camera without player driving physics.
