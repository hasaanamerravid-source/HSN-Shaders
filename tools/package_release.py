#!/usr/bin/env python3
"""Build the Modrinth-ready shader pack zip.

The archive keeps the pack files at its root (shaders/, pack.png, README.txt,
LICENSE.txt, CHANGELOG.txt), which is the layout Iris and Modrinth expect for a
shader pack.
"""
from __future__ import annotations

import argparse
import pathlib
import re
import zipfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
PACK_FILES = ("pack.png", "README.txt", "LICENSE.txt", "CHANGELOG.txt")
FIXED_TIME = (2026, 1, 1, 0, 0, 0)


def read_version() -> str:
    props = (ROOT / "shaders" / "shaders.properties").read_text(encoding="utf-8")
    match = re.search(r"^#\s*HSN-Shaders Lite\s+(\S+)", props, re.MULTILINE)
    if not match:
        raise RuntimeError("could not read version from shaders/shaders.properties")
    return match.group(1)


def add_file(archive: zipfile.ZipFile, path: pathlib.Path) -> None:
    rel = path.relative_to(ROOT).as_posix()
    info = zipfile.ZipInfo(rel, FIXED_TIME)
    info.compress_type = zipfile.ZIP_DEFLATED
    info.external_attr = 0o644 << 16
    archive.writestr(info, path.read_bytes())


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=pathlib.Path)
    args = parser.parse_args()

    version = read_version()
    output = args.output or ROOT / "dist" / f"HSN-Shaders-{version}.zip"
    output.parent.mkdir(parents=True, exist_ok=True)

    files = [ROOT / name for name in PACK_FILES]
    files += sorted((ROOT / "shaders").rglob("*"))
    files = [path for path in files if path.is_file() and path.name != ".DS_Store"]

    with zipfile.ZipFile(output, "w") as archive:
        for path in files:
            add_file(archive, path)

    with zipfile.ZipFile(output) as archive:
        bad = archive.testzip()
        if bad:
            raise RuntimeError(f"corrupt entry in {output}: {bad}")
        names = set(archive.namelist())

    required = {"shaders/shaders.properties", "shaders/realtime.properties", "README.txt", "LICENSE.txt", "pack.png"}
    missing = sorted(required - names)
    if missing:
        raise RuntimeError(f"missing from archive: {', '.join(missing)}")

    print(f"Created {output} ({output.stat().st_size} bytes, {len(names)} files, version {version})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
