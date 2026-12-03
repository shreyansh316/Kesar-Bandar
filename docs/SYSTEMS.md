# Systems Documentation — Kesar Bandar

## M0 Boot Scene (`scenes/main.tscn`, `scripts/main.gd`)
- **What it does:** Minimal verification scene displaying a lit 3D cube (`BoxMesh`), a camera, and an on-screen `Label` confirming the game boots on target hardware with the Mobile renderer.
- **How to use:** Set as `run/main_scene` in `project.godot`. Run headless (`--headless --path . --quit`) or export to Android APK.
- **Known limits:** Placeholder M0 scene only; will be replaced/expanded in M1 after APK verification on a physical phone.
