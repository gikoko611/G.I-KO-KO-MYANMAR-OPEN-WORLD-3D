#!/usr/bin/env python3
"""Download and validate the pinned CC0 mobile texture set."""
import argparse
import json
from pathlib import Path
import shutil
import sys
import tempfile
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "assets" / "manifest.json"
JPEG_MAGIC = b"\xff\xd8\xff"


def valid_jpeg(path):
    if not path.is_file() or path.stat().st_size < 32768:
        return False
    with path.open("rb") as handle:
        return handle.read(3) == JPEG_MAGIC


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--verify-only", action="store_true")
    args = parser.parse_args()
    with MANIFEST.open(encoding="utf-8") as handle:
        assets = json.load(handle)["assets"]
    failures = []
    total = 0
    for asset in assets:
        target = ROOT / asset["destination"]
        if not valid_jpeg(target) and not args.verify_only:
            target.parent.mkdir(parents=True, exist_ok=True)
            request = urllib.request.Request(asset["url"], headers={"User-Agent": "GIKoKo-AssetFetcher/1.0"})
            temporary = Path(tempfile.mkstemp(prefix=target.name, suffix=".part", dir=str(target.parent))[1])
            try:
                with urllib.request.urlopen(request, timeout=90) as response, temporary.open("wb") as output:
                    shutil.copyfileobj(response, output)
                if not valid_jpeg(temporary):
                    raise RuntimeError("invalid JPEG")
                temporary.replace(target)
            except Exception as exc:
                failures.append("%s: %s" % (asset["id"], exc))
                temporary.unlink(missing_ok=True)
        if valid_jpeg(target):
            total += target.stat().st_size
            print("OK %-32s %.2f MiB" % (asset["id"], target.stat().st_size / 1048576.0))
        else:
            failures.append("missing or invalid: %s" % target)
    if failures:
        print("\n".join(failures), file=sys.stderr)
        return 1
    print("Validated %d CC0 assets, %.2f MiB" % (len(assets), total / 1048576.0))
    return 0


if __name__ == "__main__":
    sys.exit(main())
