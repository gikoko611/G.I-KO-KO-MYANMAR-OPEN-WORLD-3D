# Batch 6: Streamed regional NPCs and safe New Game overwrite

Branch: `feature/region-npcs-confirm-dialog` (based on merged v1.1 `main`).

## What changed

| File | Change |
|---|---|
| `scripts/world/region_stream.gd` | Adds two streamed NPCs to each new region: Bagan caretaker + market trader, Shan tea seller + seed farmer, Yangon market vendor + vehicle mechanic. Their stalls, dialogue, shops, collision and schedules exist only while that region is loaded. |
| `scripts/world/npc.gd` | Adds `setup_definition()` so streamed NPCs reuse the complete existing NPC dialogue/shop/schedule implementation without adding every distant NPC to the always-loaded world layout. |
| `scripts/ui/main_menu.gd` | A used save slot is no longer deleted when a story button is tapped. A modal Yes/No confirmation names the slot and story; only `Overwrite and Start` deletes the save. Cancel and Back preserve it. |

## Performance design

- Six regional NPCs are not resident together. A region loads at 175 m and unloads beyond 220 m.
- Each active region contains two NPC KinematicBodies. The existing 0.75-second region distance check is retained.
- No new textures, native libraries or online dependency were added.
- LOW remains the Redmi 9A default.

## Redmi 9A test checklist

1. Continue an existing slot and verify the old save still loads.
2. Select New Game, select that used slot, choose a story, then press `Keep Save`; Continue must still show and load the original save.
3. Repeat and press `Overwrite and Start`; a fresh game must begin in the chosen slot.
4. Travel to Bagan and talk to U Htun and Ma Nyein. Ma Nyein's Market button must open and buy/sell must work.
5. Travel beyond 220 m from Bagan, return, and verify both NPCs respawn without duplicates.
6. In Shan, talk to Nang Kham (general shop) and Sai Long (seed shop).
7. In Yangon, talk to Daw Nilar (market) and Ko Aung (vehicle shop).
8. Open/close each dialogue and shop using touch controls; player movement must resume after closing.
9. Stay in each region for five minutes on LOW and watch for freezes, duplicated NPCs or NPCs falling through terrain.
10. Force-close after an autosave and verify the active slot can still Continue.

## Honest limitations

- Regional NPC positions reset to their home/work schedule after their region unloads and reloads; their individual walking positions are not persisted.
- Their bodies still use the optimized procedural human mesh, not authored character models.
- This change has CI validation but still requires the on-device checklist above before release.
