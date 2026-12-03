# Vehicle Physics Note — `VehicleBody3D` vs Custom Raycast Vehicle

## Comparison (Arcade Driving on Budget Android Phones)

| Criterion | `VehicleBody3D` (Built-in) | Custom Raycast Vehicle (`RigidBody3D` + 4 `RayCast3D`) |
|---|---|---|
| **Rest Stability** | Prone to subtle wheel-contact micro-jitter on slopes/curbs. | Deterministic: clamps vertical/horizontal velocity and applies rest damping below threshold. |
| **Curb & Ramp Behavior** | `VehicleWheel3D` raycasts can snag on sharp box curb edges and spike/flip the body. | Controlled spring travel + anti-roll bar + low custom Center of Mass prevents curb flips. |
| **Arcade Drift & Feel** | Built around realistic pacejka-like slip; harder to tune forgiving GTA-style handbrake slides. | Direct lateral-velocity damping (`lateral_grip` vs `handbrake_grip`) gives instant arcade feel. |
| **Differentiation** | Harder to make an auto-rickshaw feel light/tippy without breaking stability. | Every vehicle reads its own `VehicleStats` Resource (`mass`, `anti_roll_stiffness`, `lateral_grip`). |
| **Mobile CPU Cost** | C++ wheel raycasts (fast, rigid). | 4 short `RayCast3D` queries per active vehicle in GDScript — negligible on 3–4 GB phones. |

## Decision
**Pick: Custom Raycast Vehicle (`RigidBody3D` + `RayCast3D` suspension).**

**Justification:** For an open-world arcade game on budget Android phones, predictability and zero physics bugs (no curb-flipping, no rest jitter, no sinking) matter more than simulator tire physics. A custom raycast `RigidBody3D` gives us direct control over lateral grip, handbrake slides, anti-roll, rest-sleep damping, and auto-righting, all driven by a single `VehicleStats` Resource per vehicle.

---

## 7-Vehicle Stats & Measured Feel Metrics (`step_b_driving_feel_test.tscn`)

| Vehicle | Mass (kg) | Top Speed (m/s) | Steer Angle (deg) | 0–80% Time (s) | Brake Dist (m) | Turn Diam (m) | Slide Recovery (s) |
|---|---|---|---|---|---|---|---|
| **Kaali-Peeli Taxi** | 1150 | 24.0 | 30.0 | 1.30 | 7.1 | 32.9 | 0.67 |
| **Auto-Rickshaw** | 420 | 18.5 | 40.0 | 0.83 | 4.7 | 10.2 | 0.95 |
| **Garuda 350 Motorcycle** | 210 | 28.0 | 32.0 | 1.10 | 8.4 | 2.8 | 2.05 |
| **Vayu 150 Scooter** | 135 | 19.5 | 36.0 | 1.05 | 5.5 | 8.1 | 1.88 |
| **Sagar Painted Truck** | 4200 | 19.0 | 23.0 | 1.27 | 5.3 | 61.4 | 0.38 |
| **Kesar Mahanagar Bus** | 5800 | 17.5 | 26.0 | 1.22 | 4.9 | 69.0 | 0.32 |
| **Cycle Rickshaw** | 180 | 9.5 | 42.0 | 0.87 | 1.7 | 3.7 | 1.28 |
