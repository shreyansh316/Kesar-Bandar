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
