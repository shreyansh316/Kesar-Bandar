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
