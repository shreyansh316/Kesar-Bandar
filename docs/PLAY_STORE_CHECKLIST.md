# Google Play Store Checklist — Kesar Bandar (`docs/PLAY_STORE_CHECKLIST.md`)

Based on Google Play Console documentation (checked December 2026).

---

## 1. Target API Level (CRITICAL)
- **Google Play Requirement:** Since **August 31, 2026**, all new apps and app updates must target **Android 16 (API level 36)** or higher.
- **Current Local Status:** Our local Android SDK currently has `platforms;android-35` and `build-tools;35.0.1` installed. Before uploading to Google Play Console, install `platforms;android-36` and `build-tools;36.0.0` (or latest) via `sdkmanager`, and set `gradle_build/target_sdk="36"` in `export_presets.cfg`.

## 2. App Bundle & Signing
- **Format:** `.aab` (Android App Bundle), `arm64-v8a` enabled (`preset.1` `"Android AAB"` in `export_presets.cfg`).
- **Play App Signing:** Enroll in Google Play App Signing when creating the app in Play Console, and sign uploads with your **external release keystore** (never committed to Git).

## 3. Closed Testing Rules (Personal Developer Accounts)
- **Requirement (Personal accounts created after Nov 13, 2023):**
  - Run a **Closed Test** track before Production access is unlocked.
  - Minimum **12 testers** (updated from 20) must opt in via your Google Play opt-in link, install the app on physical Android devices, and remain opted-in **continuously for at least 14 consecutive days**.
  - After 14 uninterrupted days with ≥12 opted-in testers, click **"Apply for production access"** in Play Console and complete the readiness questionnaire.

## 4. Privacy Policy & Data Safety
- **Privacy Policy URL:** Mandatory for all apps (even offline apps). Host a simple static page (e.g., GitHub Pages or personal domain) stating that **Kesar Bandar** is an offline single-player game that collects **zero personal data, zero analytics, zero ads, and zero location/camera/microphone data**, storing only local game save data (`kesar_bandar_save.json`) on the user's device.
- **Data Safety Form:** Declare **"No, this app does not collect or share any user data"** (assuming no third-party SDKs/analytics/ads are added before release).

## 5. Content Rating (IARC Questionnaire)
For **Kesar Bandar** (open-world crime/action game with stylized low-poly violence, fictional crime, and street combat):
- **Violence:** Stylized/cartoonish or moderate human-on-human violence (fists, cricket bat, pistol, shotgun against NPCs/police; no realistic gore).
- **Criminal / Illegal Acts:** Fictional crime themes (debt collection, smuggling, police chase) — ensure all brands, gangs, politicians, and songs remain 100% fictional.
- **Target Age / Rating Expectation:** Expect **Teen / PEGI 12–16 / IARC 12+ or 16+** depending on final combat/dialogue intensity; do **not** target "Families / Everyone" or children under 13.

## 6. Store Listing Visual Assets
- **App Icon:** `512 × 512 px`, 32-bit PNG with alpha, sRGB, ≤ 1,024 KB. *(Replace M0 placeholder `assets/textures/icon.png` with final key art.)*
- **Feature Graphic (Mandatory):** `1,024 × 500 px`, JPEG or 24-bit PNG (no alpha). Keep key text/logo centered.
- **Phone Screenshots:** Minimum **2** (up to **8**), JPEG or 24-bit PNG (no alpha), min `320 px` / max `3,840 px` per side, aspect ratio ≤ 2:1 (recommended **1920 × 1080 px** landscape).
- **Short & Full Description:** Clearly state offline single-player, fictional 1992 coastal-India setting, and budget-phone support.
