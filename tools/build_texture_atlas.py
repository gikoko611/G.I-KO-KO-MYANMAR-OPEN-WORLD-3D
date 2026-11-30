#!/usr/bin/env python3
"""Build one 3x2 GLES2 terrain atlas from the downloaded 1K JPG files."""
import json
from pathlib import Path
import sys
from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets" / "textures" / "terrain"
OUTPUT = ROOT / "assets" / "textures" / "generated"
TILE = 512
SLOTS = [("grass","grass.jpg",0),("laterite","laterite.jpg",1),("mud","mud.jpg",2),("sand","sand.jpg",3),("rock","rock.jpg",4)]


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    atlas = Image.new("RGB", (TILE * 3, TILE * 2), (105, 93, 75))
    metadata = {"tile_size":TILE,"columns":3,"rows":2,"slots":{}}
    for name, filename, index in SLOTS:
        path = SOURCE / filename
        if not path.is_file():
            print("Missing terrain source: %s" % path, file=sys.stderr)
            return 1
        with Image.open(path) as source:
            method = getattr(Image, "Resampling", Image).LANCZOS
            tile = ImageOps.fit(source.convert("RGB"), (TILE, TILE), method=method)
            atlas.paste(tile, ((index % 3) * TILE, (index // 3) * TILE))
        metadata["slots"][name] = index
    atlas.paste(atlas.crop((TILE, 0, TILE * 2, TILE)), (TILE * 2, TILE))
    atlas.save(OUTPUT / "terrain_atlas.png", optimize=True)
    with (OUTPUT / "terrain_atlas.json").open("w", encoding="utf-8") as handle:
        json.dump(metadata, handle, indent=2, sort_keys=True)
        handle.write("\n")
    print("Built %dx%d terrain atlas" % atlas.size)
    return 0


if __name__ == "__main__":
    sys.exit(main())
