# KESAR BANDAR — Game Design Document (v0.1)

Working title. An Indian open-world crime game for Android, in the spirit of GTA Vice City, but original in setting, story and look.

> Any AI tool reading this file: follow this document. If you change a design decision, update this file and add a line to the Changelog at the bottom.

---

## 1. Vision

- **Genre:** 3D open-world action/driving, single-player, offline.
- **Platform:** Android APK first (iOS later, maybe).
- **Engine:** Godot 4 (GDScript). Can be switched to Unity later if needed.
- **Setting:** *Kesar Bandar* ("Saffron Port"), a fictional coastal city in 1992 India. Inspired by Bombay, but all names, brands, gangs and politicians are made up.
- **Look:** stylized low-poly with bold colors: hand-painted film posters, neon signs, painted truck art, monsoon-wet streets. Not realistic. This keeps it phone-friendly and visibly different from GTA.
- **Tone:** gritty but a bit humorous, with a Bollywood-melodrama heart (loyalty, betrayal, family, revenge).

## 2. Story outline (draft)

**Hero:** Ravi Kadam, 27, released after 5 years in jail for a crime he took the blame for.

**Act 1 — Out of Jail**
Ravi returns to Kesar Bandar. His old boss "Bhai" Dattu Shetty has become powerful, and Ravi's family chawl is being taken over for a luxury project. Ravi starts with small jobs: taxi runs, collecting debts, delivering parcels.

**Act 2 — The Rise**
Ravi builds his own crew: Salim (mechanic and driver), Meena (smart, runs a video-cassette shop that is a front), and Pandit (retired cricket bookie). They take over markets, smuggling routes and a cinema hall. A film-industry side plot lets Ravi do stunt-double work that turns into heists.

**Act 3 — Betrayal**
Someone in the crew sold Ravi out. The final missions cover the monsoon-night chase, the cinema showdown and a choice about the chawl and the old boss.

(Full dialogue and mission scripts come later, one act at a time.)

## 3. Characters (placeholder names, all fictional)

| Name | Role |
|---|---|
| Ravi Kadam | Player character |
| Dattu Shetty ("Bhai") | Main antagonist, local don |
| Salim | Driver/mechanic ally |
| Meena | Crew planner, runs the cassette shop |
| Pandit | Old bookie, comic mentor |
| Inspector Rathod | Corrupt police officer |

## 4. The map (vertical slice = Area 1 only)

Build one dense district first, about 1.5 km x 1.5 km, and expand later.

- **Chawl Lane:** hero's home, narrow lanes, clotheslines, tea stall.
- **Market Gali:** crowded bazaar, vendors, street food, stalls blocking the road.
- **Seafront:** promenade, hawkers, a film-poster hoarding wall.
- **Station Road:** a railway station with local trains passing (decor/animated, not driveable at first).
- **Cinema Hall:** "Rajhans Talkies" (fictional), used in missions.

Later areas: Industrial docks, film studio, hilltop bungalows, outskirts highway.

## 5. Core gameplay systems

Build in this order:

1. Third-person player movement (walk, run, jump).
2. Camera that follows the player and is touch-friendly.
3. Vehicles: enter/exit, driving physics (arcade-style, forgiving).
4. NPC pedestrians: walk paths, react to the player.
5. Traffic: cars, autos, buses following lane paths (chaotic is fine).
6. Combat: simple melee (stick/cricket bat) and a few guns, with auto-aim assist on mobile.
7. Wanted/police system: 3 levels at first.
8. Mission system: start marker, objectives, success/fail, rewards.
9. Money, health, save/load.
10. Day/night cycle and rain.

## 6. Vehicles (original designs, not real brand names)

- Kaali-peeli taxi (black-and-yellow sedan)
- Auto-rickshaw
- Thunder-style motorcycle (Bullet-like) — name TBD
- Painted truck
- Local bus
- Scooter
- Cycle rickshaw (slow, comic)

## 7. Mission list (vertical slice, 8 missions)

1. **Welcome Home** — walk from jail gate to the chawl (tutorial: movement).
2. **First Fare** — taxi tutorial, pick up a passenger, time limit.
3. **Hafta** — collect money from market shopkeepers, one refuses.
4. **Auto Chase** — chase a thief's auto through the market.
5. **Cassette Run** — deliver cargo for Meena while avoiding police.
6. **Cricket Night** — protect Pandit's betting den.
7. **Poster Wall** — sabotage a rival's film premiere.
8. **Station Showdown** — end of the slice, a fight and chase at the station.

Side activities: taxi runs, street races, stunt jumps, cricket mini-game, food stalls that restore health.

## 8. Controls (mobile)

- **Left side:** virtual joystick (move).
- **Right side:** drag to look; buttons for Action/Enter vehicle, Jump, Attack/Shoot, Sprint.
- **Driving:** on-screen steering (left/right arrows or tilt), accelerate/brake/handbrake buttons, camera toggle.
- Buttons must be large, repositionable later, with haptic feedback.
- Aim assist is on by default.

## 9. Audio

- Original or royalty-free music with a 90s Hindi film-style feel, plus a few fictional radio stations.
- Ambient sounds: horns, vendors, temple bells, azaan, trains, rain.
- Dialogue in Hinglish with subtitles in English. Voices come last.

## 10. Technical targets (budget Android phones)

- Target phones: 3-4 GB RAM, mid/low GPUs.
- 30 FPS minimum, stable.
- Low-poly models, small textures (512 px typical), baked lighting where possible.
- Limited draw distance, fog to hide pop-in, simple LODs.
- APK size goal: under 300 MB for the slice.
- Settings screen: graphics quality low/medium/high.

## 11. Project structure (Godot)

```
kesar-bandar/
  project.godot
  GAME_DESIGN.md
  assets/        (models, textures, audio)
  scenes/        (player, vehicles, npcs, ui, world)
  scripts/       (GDScript)
  data/          (missions as JSON/Resources)
  .gitignore     (Godot template)
```

## 12. Milestones

- **M0:** project set up, on GitHub, builds an APK that opens on a phone.
- **M1:** grey-box block with a player and joystick controls.
- **M2:** drivable taxi, camera, enter/exit.
- **M3:** pedestrians, traffic, police system.
- **M4:** mission system and missions 1-3.
- **M5:** Area 1 art pass (Indian look), audio, missions 4-8.
- **M6:** optimization, bug fixing, playtest on 3+ phones.

## 13. Legal and safety rules

- No real brand names, logos, film titles, songs, politicians, or real gang/person names.
- Check the license of every AI-generated or downloaded asset before including it.
- Keep a `CREDITS.md` listing asset sources and licenses.

## 14. Open questions

- Final city and game name?
- Which guns and how much violence (rating target)?
- Hindi/Hinglish text, or multiple languages later?
- Monetization: none (free/offline) or a paid app?

## Changelog

- v0.1 — first draft.
