# Roadmap and honest status (V2 PRO master prompt)

This file tracks the V2 PRO master prompt against what is actually in the source. "Done" means code exists in this repository; it does not mean the feature has been tested on a Redmi 9A. Only an on-device test can confirm FPS, RAM and touch behaviour.

## Completed implementation batches

### Batch 1: Redmi 9A foundation hardening

- LOW graphics preset is the first-launch default.
- Graphics indices are clamped and LOW rain particles are reduced.
- Crash-safe atomic save/settings writes with backup fallback.
- Cyber Neon Green + Midnight Gold UI foundation and branded splash.

### Batch 2: Mobile movement controls and CI gate

- Dedicated Crouch/Stand and first/third-person touch controls.
- Feature branches receive an APK artifact before review.
- CI rejects GDScript parse errors and rejects an accidental ARM64 payload.
- Myanmar UI text was deliberately deferred because Godot 3.5 complex-text shaping needs an on-device rendering test.

### Batch 3: Three save slots

- Three independent crash-safe local save slots.
- Main-menu slot picker and save summaries.
- Legacy single save migrates through slot 1.
- Current slot is used by manual save, 90-second autosave and Save & Quit.

### Batch 4: CC0 visual asset foundation

- Five-surface terrain atlas on MEDIUM/HIGH; LOW retains cheap vertex colours.
- World-space terrain blending for grass, laterite, mud, sand and rock.
- CC0 bark on streamed trunks and weathered planks on placeable building walls.
- Reproducible offline-at-runtime asset pipeline, credits and APK asset/size checks.

### Batch 5: Regional world expansion (merged in v1.1)

- Bagan temple plains (280, 30), Shan highlands with lake (245, 300) and Yangon riverside district (-300, 225) as streamed content.
- World grows to +/-480 m; chunks are still only built around the player.
- Six new LOCATIONS, RG1-RG5 region mission chain reached from MS8, S7 side quest.
- Region landmarks load within 175 m and are freed beyond 220 m.

### Batch 6: Regional NPCs and safe New Game overwrite

- Two streamed NPCs per new region (Bagan caretaker and market trader; Shan tea seller and seed farmer; Yangon vendor and vehicle mechanic), each with dialogue and a working shop.
- NPC script accepts an inline definition so regional NPCs are freed with their region instead of living in the permanent world layout.
- Starting a New Game on a used slot asks for an explicit "Overwrite and Start" confirmation; "Keep Save" and Back leave the slot untouched.

## Status against the master prompt

| Prompt section | Status | Notes |
|---|---|---|
| 2. Godot 3.5.2 / GLES2 / ARMv7 export | Done in CI | CI exports armeabi-v7a and checks the APK payload. Phone installation still needs testing |
| 3. Regions | Partial | River valley, Bagan plains, Shan highlands and Yangon district exist as streamed primitives. No Irrawaddy river region yet; buildings are untextured |
| 4. Player | Partial | Walk, run, jump, swim, crouch and first/third-person toggle exist. Touch/device test still required |
| 5. Farming (12 crops) | Done in source | Needs on-device balance test |
| 6. Survival | Done in source | Health, stamina, hunger, thirst, food, water and sleep exist |
| 7. NPC and animal AI | Partial | 11 valley NPCs plus 6 streamed regional NPCs with schedules and shops. Regional NPC positions are not saved. Animals exist only in the valley |
| 8. Vehicles | Partial | Several vehicles exist; dedicated fishing boat is missing. Yangon mechanic sells vehicles |
| 9. Missions (20+) | Done in source | 88 valley missions plus RG1-RG5 and S7 |
| 10. Day/night and weather | Done in source | Seasonal visuals remain limited |
| 12. UI | Partial | Branded theme, touch controls and overwrite confirmation exist. Myanmar text is not shipped yet |
| 13. Save/load | Done in source | Three slots, atomic writes, backups, legacy slot-1 migration, overwrite confirmation |
| 15. Audio | Placeholder | Audio is procedural synth; recorded Myanmar ambience is not present. Regions reuse valley/forest ambience |
| 16. Optimisation | Partial | Chunk streaming, region streaming, MultiMesh scatter, LOW fallback and presets exist. Redmi 9A profiling is still required |
| Art | Partial | CC0 terrain/bark/plank textures are integrated; models and audio remain procedural placeholders |

## Next implementation batches

1. Batch 7: region missions given by regional NPCs (Bagan delivery, Shan tea run, Yangon trade) and regional NPCs on the map.
2. Batch 8: Irrawaddy river region with fishing village, dedicated fishing boat and river ambience.
3. Batch 9: recorded CC0 ambience/footstep audio with synth fallback.
4. Batch 10: Kenney CC0 models for trees, vehicles and props once the ZIPs are committed under `assets/`.
5. Profile on the Redmi 9A after every batch and reduce the next batch if memory or frame time exceeds budget.

## Required phone test

1. Download the latest successful feature-branch APK artifact.
2. Install it on Xiaomi Redmi 9A without uninstalling the previous build.
3. Test splash, LOW default, three save slots, overwrite confirmation, touch controls, first/third person and crouch.
4. Compare LOW and MEDIUM while crossing at least eight terrain chunks for 15 minutes each.
5. Walk or drive to Bagan, Shan and Yangon; talk to and trade with each regional NPC.
6. Record crashes, visible stutter, approximate FPS, APK size and whether Android kills the app.
7. Report the failing action and selected slot if a save does not restore correctly.
