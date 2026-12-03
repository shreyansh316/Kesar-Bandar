# Release, Privacy & Permissions Checklist — Kesar Bandar (`docs/RELEASE_CHECKLIST.md`)

## 1. Privacy & Permissions Review
- **Offline Single-Player:** No network requests, no analytics SDKs, no ads, no user account collection.
- **Android Permissions (`export_presets.cfg`):** Only standard Godot runtime permissions; no Camera, Microphone, Contacts, or Fine Location permissions requested.
- **Legal / Fictional Naming:** All brands, vehicles (*Garuda 350*, *Vayu 150*, *Sagar*, *Kesar Mahanagar*), shops (*Ramesh Chai*, *Meena Video*, *Rajhans Talkies*), and characters are 100% fictional. All assets are logged in `CREDITS.md`.

## 2. Release-Signed AAB Instructions (User Action Outside Repo)
1. Generate a release keystore **outside the repository** (e.g. `C:\Users\shrey\.android\kesar-bandar-release.keystore`):
   ```powershell
   & "$env:LOCALAPPDATA\Java\jdk-17.0.21.1+2\bin\keytool.exe" -genkey -v -keystore "$env:USERPROFILE\.android\kesar-bandar-release.keystore" -alias kesarbandar -keyalg RSA -keysize 2048 -validity 10000
   ```
2. Back up the keystore and passwords securely (never commit to Git).
3. In Godot `export_presets.cfg`, set `gradle_build/use_gradle_build=true`, `gradle_build/export_format=1` (AAB), and point `keystore/release` to your external release keystore.
4. Export release AAB:
   ```powershell
   .\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --export-release "Android" "build/kesar-bandar-release.aab"
   ```
