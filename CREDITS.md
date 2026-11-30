# Third-party asset credits

The game code and procedural meshes are original to this repository. The Android build downloads the following texture sources at build time. Every listed texture is distributed by Poly Haven under **CC0 1.0 Universal**, which permits commercial use, modification and redistribution without attribution. Attribution is included here for transparency.

| Asset | Use in game | Source |
|---|---|---|
| Sparse Grass | Grass terrain | https://polyhaven.com/a/sparse_grass |
| Red Laterite Soil Stones | Roads and dry temple terrain | https://polyhaven.com/a/red_laterite_soil_stones |
| Brown Mud Leaves 01 | Farm and wet soil terrain | https://polyhaven.com/a/brown_mud_leaves_01 |
| Coast Sand 01 | Riverbanks and lake shores | https://polyhaven.com/a/coast_sand_01 |
| Rocky Terrain 02 | Highlands and steep terrain | https://polyhaven.com/a/rocky_terrain_02 |
| Bark Willow 02 | Streamed tree trunks | https://polyhaven.com/a/bark_willow_02 |
| Weathered Brown Planks | Placeable building walls | https://polyhaven.com/a/weathered_brown_planks |

Licence: https://creativecommons.org/publicdomain/zero/1.0/

Exact 1K source URLs and local destinations are pinned in `assets/manifest.json`. The build validates JPEG headers, creates a 1536x1024 terrain atlas and rejects missing assets. No asset is loaded from the network while the game is running.
