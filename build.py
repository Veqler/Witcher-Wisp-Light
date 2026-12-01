"""Rebuild the original v0.5.1 distribution from its shipped sources."""

import hashlib
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parent
VERSION = "0.5.1"
RELEASE_DATE = (2026, 11, 10, 0, 0, 0)


def build():
    manifest_bytes = (ROOT / "MANIFEST.json").read_bytes()
    manifest = json.loads(manifest_bytes)
    if manifest["version"] != VERSION:
        raise ValueError("Unexpected manifest version")

    files = {"MANIFEST.json": manifest_bytes}
    for name, expected_hash in manifest["files"].items():
        source = ROOT / name
        if name in {"DRAGONLANTERN_LICENSE.txt", "THIRD_PARTY_LICENSES.md"}:
            source = ROOT / "third_party" / name
        contents = source.read_bytes()
        if hashlib.sha256(contents).hexdigest() != expected_hash:
            raise ValueError(f"Release source differs from the manifest: {name}")
        files[name] = contents

    archive = ROOT / "dist" / f"WitcherWispLight-CombatJump-{VERSION}.zip"
    archive.parent.mkdir(exist_ok=True)
    with ZipFile(archive, "x", ZIP_DEFLATED) as package:
        for name, contents in sorted(files.items()):
            entry = ZipInfo(name, RELEASE_DATE)
            entry.create_system = 0
            entry.external_attr = 0o100644 << 16
            entry.compress_type = ZIP_DEFLATED
            package.writestr(entry, contents)
    print(f"{hashlib.sha256(archive.read_bytes()).hexdigest()}  {archive.name}")


if __name__ == "__main__":
    build()
