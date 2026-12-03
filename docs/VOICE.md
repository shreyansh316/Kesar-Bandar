# Voice & Dialogue Plan — Kesar Bandar (`docs/VOICE.md`)

## 1. Status: PLACEHOLDER (No TTS Shipped)
- All dialogue lines currently display **Hinglish text + English subtitles** via `DialogueManager` (`scripts/ui/dialogue_manager.gd`).
- Optional audio playback looks up `res://assets/audio/voice/<voice_id>.ogg` automatically when present.
- **Placeholder policy:** Any temporary TTS generated during development is strictly marked `[PLACEHOLDER_TTS]` and will NOT be shipped as final voice without explicit user approval and commercial license verification in `CREDITS.md`.

## 2. Swapping In Real Voice Actors
1. Record or license `.ogg` (Vorbis, mono, 44.1 kHz, normalized -3 dB) per `voice_id` from `data/dialogue/*.json`.
2. Place files in `assets/audio/voice/<voice_id>.ogg` (e.g., `assets/audio/voice/m01_ravi_01.ogg`).
3. No GDScript code changes are required — `DialogueManager` loads `res://assets/audio/voice/<voice_id>.ogg` if `ResourceLoader.exists(...)` is true.

## 3. Character Voice Profiles
| Character | Role | Tone / Emotion Notes |
|---|---|---|
| Ravi Kadam | Protagonist (27) | Grounded, dry humor, calm under pressure |
| Salim | Mechanic / Driver | Fast-talking, street-smart Bombay tapori cadence |
| Meena | Cassette Shop Planner | Sharp, witty, confident |
| Pandit | Retired Bookie | Dramatic, comic elder mentor |
| Dattu Shetty ("Bhai") | Antagonist | Deep, measured, menacing |
| Inspector Rathod | Corrupt Cop | Curt, transactional, arrogant |
