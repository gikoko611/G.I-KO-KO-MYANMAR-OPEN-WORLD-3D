# Batch 5: Regional world expansion (Bagan, Shan, Yangon)

Branch: `feature/regional-world-expansion` (stacked on PR #4).

## What changed

| File | Change |
|---|---|
| `scripts/autoload/terrain_gen.gd` | Three new regions (Bagan plains at 280,30; Shan highlands + lake at 245,300; Yangon at -300,225), `region_id()`, connecting roads, region-specific colours/textures/props. `randomize()` restored in `_ready()`. |
| `scripts/autoload/props.gd` | New `palm()`, `temple_ruin()`, `road_slab()`, `urban_building()` built from the existing primitives. |
| `scripts/world/region_stream.gd` | Loads a region's landmarks when the player is within 175 m and frees them beyond 220 m. |
| `scripts/world/region_landmark.gd` | Interaction only (Drink at the Shan lake, Inspect elsewhere). Discovery/reward is done once by `world._check_discoveries`. |
| `scripts/world/world.gd` | Adds `RegionStream`; chunk range -10..9 (world is now +/-480 m); water plane 960 m. |
| `scripts/ui/minimap.gd`, `scripts/ui/panel_map.gd` | Map extents 480/960, title "Map of Myanmar". |
| `scripts/autoload/item_db.gd` | Six new LOCATIONS; legacy town renamed "Riverside Market Town". |
| `scripts/missions/mission_data.gd` | RG1-RG4 region chain; MS8 now leads into RG1. |

## Phone test checklist (Redmi 9A, LOW preset)

1. Load an old save: game starts normally, no crash, old locations still discovered.
2. Open the map: title reads "Map of Myanmar", valley is in the centre, land extends further in every direction.
3. Walk/drive east along the road from the market town (160,40) to Bagan (280,30): red laterite ground, brick temples appear around 175 m out, "Discovered! Bagan Temple Plains (+200 kyat)" shows exactly once.
4. Keep going to (320,6): gold pagoda, discovery once.
5. Road from the pagoda hill (120,158) climbs to the Shan village (245,300): huts on a hillside, lake at (205,335) with docks and two boats. Interact with the shrine at the lake: "Drink" restores thirst.
6. West road from the village to Yangon (-300,225): dark streets, 2-4 storey shophouses, stalls, big pagoda at (-300,300).
7. Leave a region and come back: landmarks unload past 220 m and reload. No memory growth after 10 minutes of travelling.
8. Complete MS8 (level 5): "Road to Bagan" (RG1) is offered automatically.
9. FPS note while standing inside Bagan and inside Yangon on LOW.

## Known gaps

- No NPCs, shops or ambience changes inside the new regions yet.
- Regional buildings are procedural primitives, no textures beyond the terrain atlas (MEDIUM only).
- New Game overwrite dialog and audio file fallback are still pending.
- Not yet tested on the phone.
