#!/usr/bin/env python3
"""Fetch the pinned CC0 mobile asset set declared in assets/manifest.json.

The source JPG files are deliberately kept out of Git. CI downloads them before
Godot's import pass, validates each image, and exports the imported resources in
the APK. A local developer runs the same command after cloning the repository.
"""

import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import sys
import tempfile
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "assets" / "manifest.json"
USER_AGENT = "GIKoKo-AssetFetcher/1.0 (+https://github.com/gikoko611/G.I-KO-KO-MYANMAR-OPEN-WORLD-3D)"
JPEG_MAGIC = b"\xff\xd8\xff"


def digest(path: Path) -> str:
    md5 = hashlib.md5()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b""):
            md5.update(block)
    return md5.hexdigest()


def valid_jpeg(path: Path, expected_md5: str = "") -> bool:
    if not path.is_file() or path.stat().st_size < 32 * 1024:
        return False
    with path.open("rb") as handle:
        if handle.read(3) != JPEG_MAGIC:
            return False
    return not expected_md5 or digest(path) == expected_md5.lower()


def download(url: str, output: Path) -> None:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=90) as response, output.open("wb") as target:
        if response.status != 200:
            raise RuntimeError("HTTP %s for %s" % (response.status, url))
        shutil.copyfileobj(response, target)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--verify-only", action="store_true")
    parser.add_argument("--force", action="store_true")
    args = parser.parse_args()

    with MANIFEST.open("r", encoding="utf-8") as handle:
        manifest = json.load(handle)
    assets = manifest.get("assets", [])
    if not assets:
        print("Asset manifest is empty", file=sys.stderr)
        return 1

    failures = []
    total = 0
    for asset in assets:
        target = ROOT / asset["destination"]
        expected = asset.get("md5", "")
        if not args.force and valid_jpeg(target, expected):
            print("OK    %-34s %7.2f MiB" % (asset["id"], target.stat().st_size / 1048576.0))
            total += target.stat().st_size
            continue
        if args.verify_only:
            failures.append("missing or invalid: %s" % asset["destination"])
            continue

        target.parent.mkdir(parents=True, exist_ok=True)
        fd, temporary_name = tempfile.mkstemp(prefix=target.name + ".", suffix=".part", dir=str(target.parent))
        os.close(fd)
        temporary = Path(temporary_name)
        try:
            print("GET   %s" % asset["url"])
            download(asset["url"], temporary)
            if not valid_jpeg(temporary, expected):
                raise RuntimeError("downloaded file failed JPEG/hash validation")
            temporary.replace(target)
            total += target.stat().st_size
            print("SAVED %-34s %7.2f MiB" % (asset["id"], target.stat().st_size / 1048576.0))
        except Exception as exc:  # Report all failed assets together.
            failures.append("%s: %s" % (asset["id"], exc))
            temporary.unlink(missing_ok=True)

    if failures:
        for failure in failures:
            print("ERROR " + failure, file=sys.stderr)
        return 1
    print("Validated %d CC0 assets, %.2f MiB source data" % (len(assets), total / 1048576.0))
    return 0


if __name__ == "__main__":
    sys.exit(main())
