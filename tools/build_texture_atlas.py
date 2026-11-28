#!/usr/bin/env python3
"""Build one GLES2-friendly 3x2 atlas from the downloaded 1K terrain JPGs."""

import json
from pathlib import Path
import sys

try:
    from PIL import Image, ImageOps
except ImportError:
    print("Pillow is required: python3 -m pip install Pillow", file=sys.stderr)
    raise

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets" / "textures" / "terrain"
OUTPUT = ROOT / "assets" / "textures" / "generated"
TILE = 512
SLOTS = [
    ("grass", "grass.jpg", 0),
    ("laterite", "laterite.jpg", 1),
    ("mud", "mud.jpg", 2),
    ("sand", "sand.jpg", 3),
    ("rock", "rock.jpg", 4),
]


def main() -> int:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    atlas = Image.new("RGB", (TILE * 3, TILE * 2), (105, 93, 75))
    metadata = {"tile_size": TILE, "columns": 3, "rows": 2, "slots": {}}
    for name, filename, index in SLOTS:
        path = SOURCE / filename
        if not path.is_file():
            print("Missing terrain source: %s" % path, file=sys.stderr)
            return 1
        with Image.open(path) as source:
            source = ImageOps.fit(source.convert("RGB"), (TILE, TILE), method=Image.Resampling.LANCZOS)
            x = (index % 3) * TILE
            y = (index // 3) * TILE
            atlas.paste(source, (x, y))
        metadata["slots"][name] = index
    # Last slot repeats laterite to prevent edge bleed from undefined pixels.
    repeated = atlas.crop((TILE, 0, TILE * 2, TILE))
    atlas.paste(repeated, (TILE * 2, TILE))
    atlas.save(OUTPUT / "terrain_atlas.png", optimize=True)
    with (OUTPUT / "terrain_atlas.json").open("w", encoding="utf-8") as handle:
        json.dump(metadata, handle, indent=2, sort_keys=True)
        handle.write("\n")
    print("Built %dx%d terrain atlas" % atlas.size)
    return 0


if __name__ == "__main__":
    sys.exit(main())
