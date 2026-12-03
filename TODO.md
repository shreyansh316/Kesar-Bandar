# TODO — Kesar Bandar

## M0: Project Setup & Blank APK
- [x] Initialize `project.godot` (Godot 4.7.2, Mobile renderer)
- [x] Create project folder structure (`assets/`, `scenes/`, `scripts/`, `data/`, `docs/`)
- [x] Add `.gitignore`, `CREDITS.md`, `BUGS.md`, `docs/SYSTEMS.md`
- [x] Create M0 test scene (`scenes/main.tscn`) with cube and label
- [x] Install OpenJDK 17 and Android SDK (cmdline-tools, platform-tools, build-tools, android-35)
- [x] Generate `debug.keystore` and configure Godot Editor Settings (Android SDK & JDK 17 paths)
- [x] Export debug APK (`build/kesar-bandar-m0-debug.apk`)
- [x] Confirm debug APK installs & runs on a real Android phone
- [x] Initialize Git repository (`main` + `origin` remote) and make first commit
- [ ] Push `main` to GitHub (`https://github.com/shreyansh316/Kesar-Bandar.git`)

## M1: Grey-box & Player
- [x] Grey-box Chawl Lane (`scenes/world/chawl_lane.tscn`)
- [x] Third-person Ravi controller (`scenes/player/ravi.tscn`)
- [x] Anti-clipping follow camera (`scenes/player/follow_camera.tscn`)
- [x] Multi-touch virtual joystick, look-drag, action buttons, and debug FPS/frame-time HUD (`scenes/ui/mobile_hud.tscn`)
- [x] Confirm M1 controls, camera anti-clipping, and 30+ FPS on real phone

## M2: Vehicles (Taxi First)
- [x] Write `VehicleBody3D` vs Custom Raycast Vehicle physics note (`docs/VEHICLE_PHYSICS.md`)
- [x] Create `VehicleStats` Resource and `taxi_stats.tres`
- [x] Build Kaali-Peeli Taxi (`scenes/vehicles/taxi.tscn`) with enter/exit, auto-right, and audio
- [x] Add Driving HUD mode + chase camera vehicle mode
- [x] Build & pass scripted `taxi_test_course.tscn` (8/8 checks)
- [x] Clone taxi system for Auto-Rickshaw (lighter, tippier, tighter turns) and pass `auto_rickshaw_test_course.tscn` (8/8 checks)
- [ ] Verify Phase 3 Taxi & Auto-Rickshaw on phone

## Phase 4: More Vehicles
- [x] Motorcycle, Scooter, Painted Truck, Local Bus, Cycle Rickshaw (`VehicleStats` + scenes + 40/40 scripted test checks)
- [ ] Verify Phase 4 vehicles on phone

## Phase 5: World Area 1 Grey-Box
- [x] 1.5 km × 1.5 km district (Chawl Lane, Market Gali, Seafront, Station Road, Rajhans Talkies) + NavMesh (390 polys) + culling
- [ ] Verify Phase 5 Area 1 FPS & collisions on phone

## Phase 6: Pedestrians
- [x] `NavigationAgent3D` NPCs, state machine, reactions, pooling, quality cap (12/20/30)
- [ ] Verify Phase 6 pedestrian behavior & FPS on phone

## Phase 7: Traffic
- [x] Lane-path traffic, yielding, honking, pooling, stuck-detection/respawn
- [ ] Verify Phase 7 traffic & FPS on phone

## Phase 8: Combat
- [x] Melee + guns, touch auto-aim assist, health/damage, weapon switching, death/recovery
- [ ] Verify Phase 8 combat & auto-aim on phone

## Phase 9: Police & Wanted System
- [x] 3 wanted levels, witnesses, foot/vehicle police, escape rules, busted/wasted flow
- [ ] Verify Phase 9 police chases & escape on phone

## Phase 10: Mission System & Missions 1–3
- [x] Data-driven mission system + Missions 1–3 (`Welcome Home`, `First Fare`, `Hafta`) + save/load
- [ ] Verify Phase 10 missions & HUD on phone

## Phase 11: Characters, Dialogue & Voice
- [x] Named characters, Hinglish dialogue + English subtitles, `docs/VOICE.md`
- [ ] Verify Phase 11 dialogue & subtitles on phone

## Phase 12: Missions 4–8 & Side Activities
- [x] Missions 4–8 + taxi runs, street races, stunt jumps, cricket mini-game, food stalls, QA skip
- [ ] Verify Phase 12 missions & side activities on phone

## Phase 13: Art Pass (Indian Look)
- [x] Stylized textures (<=512px), film hoardings, signboards, truck art, clotheslines, wires, water tanks, puddles
- [ ] Verify Phase 13 visual look & FPS on phone

## Phase 14: Audio, Weather & Atmosphere
- [x] Audio buses, fictional radio, ambient audio, day/night cycle, monsoon rain
- [ ] Verify Phase 14 audio & weather FPS on phone

## Phase 15: Menus, Save, Optimization & Release
- [x] Main/Pause/Settings menu, persistent save/load, localization strings, soak test, release/privacy docs
- [ ] Real-phone verification (3+ phones, 30-min soak, thermal/heat, audio balance)
- [ ] External release keystore + release AAB (`docs/RELEASE_CHECKLIST.md`)
