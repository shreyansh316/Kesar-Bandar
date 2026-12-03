# Bugs — Kesar Bandar

Format for every entry:
- **ID & Title**
- **Status:** Open / Fixed
- **Observed:** What happened
- **Repro:** Exact steps to reproduce
- **Fix:** What was changed
- **Verification:** Command/test proving it is fixed

---

- **BUG-001: WAV loop duplication & premature quit leaked 2 ObjectDB instances at exit**
  - **Status:** Fixed
  - **Observed:** `taxi_test_course.tscn` printed `WARNING: 2 ObjectDB instances were leaked at exit` and `ERROR: 1 resources still in use at exit`.
  - **Repro:** Run `Godot_v4.7.2-stable_win64_console.exe --headless --path . res://scenes/tests/taxi_test_course.tscn` while calling `AudioStreamWAV.duplicate()` at runtime and `get_tree().quit()` in the same physics frame as `find_safe_exit_position()`.
  - **Fix:** Enabled native `edit/loop_mode=1` in `engine_loop.wav.import` and `skid_loop.wav.import`, removed runtime `.duplicate()`, called `taxi.set_occupied(false)`, and quit on the next physics tick.
  - **Verification:** Re-ran `taxi_test_course.tscn` headless — exited with code `0`, 0 errors, 0 warnings, `ALL PASSED`.

- **BUG-002: Test 3 (Tight Turn) collided with north wall during automated course**
  - **Status:** Fixed
  - **Observed:** `Tight Turn & Handbrake` reported `FAIL (yaw_delta=0.0deg)` because Test 2 accelerated the taxi straight to `z = -30` and Test 3 ran into the wall at `z = -41`.
  - **Repro:** Run `taxi_test_course.tscn` without resetting position before Test 3.
  - **Fix:** Reset taxi to `(0, 0.25, 25)` with `-16 m/s` forward velocity at the start of Test 3.
  - **Verification:** Re-ran `taxi_test_course.tscn` headless — `Tight Turn & Handbrake: PASS (yaw_delta=72.4deg up_y=1.00)`.

- **BUG-003: Phase 4 Bus yaw inertia & CycleRickshaw wall reach in test course**
  - **Status:** Fixed
  - **Observed:** `Bus` turned only `19.7deg` in 1.2s due to `7.6m` chassis rotational inertia, `Motorcycle` lean reset to `0` under handbrake stop, and `CycleRickshaw` (`9.5 m/s`) did not reach `z = -41` wall in `2.0s` from `z = -22`.
  - **Repro:** Run `phase04_vehicles_test.tscn` before `turn_torque_multiplier` and test start-point adjustment.
  - **Fix:** Added `turn_torque_multiplier` to `VehicleStats` (`11.5` for Bus, `9.5` for Motorcycle), tracked `_max_lean` during non-handbrake turn for 2-wheelers, and started Wall Crash test at `z = -27`.
  - **Verification:** Re-ran `phase04_vehicles_test.tscn` — all 5 vehicles passed 8/8 checks (40/40 PASS, exit code 0).
