# Batch 4: CC0 visual asset foundation

## Scope

This batch replaces flat terrain colours on MEDIUM/HIGH with five blended CC0 surfaces while preserving the cheapest vertex-colour path on LOW. It also textures streamed tree trunks and the main wall mesh of placeable buildings. The game remains fully offline after installation.

## Technical implementation

- Seven pinned Poly Haven 1K diffuse textures, all CC0.
- A build-time 1536x1024 RGB atlas containing grass, laterite, mud, sand and rock.
- One GLES2 spatial shader and one terrain sampler per fragment.
- Vertex RGBA stores four biome weights; grass is computed as the remainder.
- World-coordinate UVs prevent seams between 48-metre streamed chunks.
- LOW does not bind the terrain atlas and retains the existing vertex colours.
- Missing local assets fall back to procedural colours/materials without a crash.
- CI downloads and validates assets before Godot import, rejects script/shader errors, confirms the atlas is packaged and enforces a 100 MiB APK ceiling.

## Redmi 9A test checklist

1. Install over the previous build so existing save slots remain available.
2. Start on LOW and confirm terrain still uses simple colours with no pink or black meshes.
3. Change to MEDIUM. Confirm grass, red roads/dry temple ground, farm mud, river sand and mountain rock appear without chunk-edge seams.
4. Walk or drive across at least eight chunk boundaries for 15 minutes.
5. Return to LOW and confirm nearby chunks switch back to flat colours without a crash.
6. Inspect trees: trunks should show bark while canopies remain low-poly green.
7. Place a farmhouse or barn and confirm its main walls show weathered planks while doors and roofs retain distinct colours.
8. Force-close the app, reopen it and load each used save slot.
9. Record approximate FPS on LOW and MEDIUM, APK size, overheating, visual corruption and any Android low-memory kill.

## Known limits

- This is a texture/material pass, not a replacement model pack. Vehicles, people, animals and most structures still use procedural low-poly meshes.
- LOW intentionally looks simpler to protect the Helio G25 GPU.
- Normal, roughness and displacement maps are excluded to control GPU cost, memory and APK size.
- The APK is expected to remain well below 100 MiB. Empty padding will not be added merely to reach a size target.
- CI validates import/export, but only the Redmi 9A device test can confirm sustained frame rate and memory behaviour.
