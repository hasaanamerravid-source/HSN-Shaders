#!/usr/bin/env python3
"""Compile-check every HSN-Shaders program with glslangValidator.

The pack uses OptiFine/Iris style #include directives and compatibility-profile
GLSL, which glslang does not expand on its own. This tool inlines includes,
applies option overrides the same way a shader profile would, compiles every
vertex and fragment stage, and links each program pair.

Examples:
    python3 tools/validate_shaders.py
    python3 tools/validate_shaders.py --set WATER_WAVES --set SSAO_ENABLED
    python3 tools/validate_shaders.py --set SHADOW_QUALITY=0 --set '!POST_PROCESSING'
"""
from __future__ import annotations

import argparse
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent

STAGE_DEFINES = {
    "MC_RENDER_STAGE_NONE": "0",
    "MC_RENDER_STAGE_SKY": "1",
    "MC_RENDER_STAGE_SUNSET": "2",
    "MC_RENDER_STAGE_CUSTOM_SKY": "3",
    "MC_RENDER_STAGE_SUN": "4",
    "MC_RENDER_STAGE_MOON": "5",
    "MC_RENDER_STAGE_STARS": "6",
    "MC_RENDER_STAGE_VOID": "7",
    "MC_RENDER_STAGE_DEBUG": "8",
}

INCLUDE_RE = re.compile(r'^\s*#include\s+"([^"]+)"\s*$', re.MULTILINE)
DEFINE_RE = re.compile(r'^\s*(//\s*)?#define\s+([A-Za-z_][A-Za-z0-9_]*)(?:\s+([^/\n]+))?$')


def apply_overrides(text: str, overrides: dict[str, str | None]) -> str:
    """Rewrite option defines in settings.glsl for one simulated profile."""
    if not overrides:
        return text
    kept = []
    for line in text.splitlines():
        match = DEFINE_RE.match(line)
        if match and match.group(2) in overrides:
            continue
        kept.append(line)

    injected = []
    for name, value in overrides.items():
        if value is None:
            injected.append(f"#undef {name}")
        elif value == "":
            injected.append(f"#define {name}")
        else:
            injected.append(f"#define {name} {value}")

    result = "\n".join(kept)
    guard = re.search(r"^#ifndef\s+HSN_SETTINGS_GLSL\s*\n#define\s+HSN_SETTINGS_GLSL\s*$", result, re.MULTILINE)
    if guard:
        result = result[: guard.end()] + "\n" + "\n".join(injected) + result[guard.end() :]
    else:
        result = "\n".join(injected) + "\n" + result
    return result + "\n"


def preprocess(
    path: pathlib.Path,
    shaders_root: pathlib.Path,
    overrides: dict[str, str | None],
    stack: tuple[str, ...] = (),
) -> str:
    key = str(path)
    if key in stack:
        raise RuntimeError(f"include cycle: {' -> '.join(stack + (key,))}")
    text = path.read_text(encoding="utf-8")
    if path.name == "settings.glsl":
        text = apply_overrides(text, overrides)

    def replace(match: re.Match[str]) -> str:
        target = shaders_root / match.group(1).lstrip("/")
        if not target.exists():
            raise FileNotFoundError(f"missing include {match.group(1)} from {path}")
        return preprocess(target, shaders_root, overrides, stack + (key,))

    return INCLUDE_RE.sub(replace, text)


def inject_defines(source: str) -> str:
    lines = source.splitlines()
    version = None
    rest = []
    for line in lines:
        if version is None and re.match(r"^\s*#version\b", line):
            version = line
        else:
            rest.append(line)
    if version is None:
        raise RuntimeError("missing #version directive")
    injected = [version, "// --- injected by validate_shaders.py ---"]
    injected += [f"#define {name} {value}" for name, value in STAGE_DEFINES.items()]
    return "\n".join(injected + rest) + "\n"


def run_glslang(glslang: str, args: list[str]) -> tuple[bool, str]:
    proc = subprocess.run([glslang, *args], capture_output=True, text=True)
    return proc.returncode == 0, (proc.stdout + proc.stderr).strip()


def collect_programs(shaders_root: pathlib.Path) -> list[tuple[pathlib.Path, pathlib.Path | None]]:
    programs = []
    for vsh in sorted(shaders_root.glob("*.vsh")):
        fsh = shaders_root / f"{vsh.stem}.fsh"
        programs.append((vsh, fsh if fsh.exists() else None))
    for fsh in sorted(shaders_root.glob("*.fsh")):
        if not (shaders_root / f"{fsh.stem}.vsh").exists():
            programs.append((shaders_root / f"{fsh.stem}.vsh", fsh))
    return programs


def parse_overrides(items: list[str]) -> dict[str, str | None]:
    overrides: dict[str, str | None] = {}
    for item in items:
        if item.startswith("!"):
            overrides[item[1:]] = None
        elif "=" in item:
            key, value = item.split("=", 1)
            overrides[key] = value
        else:
            overrides[item] = ""
    return overrides


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--shaders", type=pathlib.Path, default=ROOT / "shaders")
    parser.add_argument("--glslang", default=os.environ.get("GLSLANG") or shutil.which("glslangValidator"))
    parser.add_argument("--set", action="append", default=[], metavar="OPTION", help="profile override, e.g. WATER_WAVES or !BLOOM_ENABLED")
    args = parser.parse_args()

    if not args.glslang:
        print("glslangValidator was not found. Install glslang-tools or pass --glslang PATH.", file=sys.stderr)
        return 2

    shaders_root = args.shaders.resolve()
    overrides = parse_overrides(args.set)
    stage_failures = 0
    link_failures = 0
    checked = 0

    for vsh, fsh in collect_programs(shaders_root):
        sources: dict[str, str] = {}
        ok_program = True
        for stage, path in (("vert", vsh), ("frag", fsh)):
            if path is None:
                continue
            checked += 1
            label = f"{path.stem}.{'vsh' if stage == 'vert' else 'fsh'}"
            try:
                source = inject_defines(preprocess(path, shaders_root, overrides))
                sources[stage] = source
                with tempfile.TemporaryDirectory(prefix="hsn-glsl-") as td:
                    temp = pathlib.Path(td) / f"program.{stage}"
                    temp.write_text(source, encoding="utf-8")
                    ok, output = run_glslang(args.glslang, ["-S", stage, str(temp)])
            except Exception as exc:  # noqa: BLE001
                ok, output = False, f"{type(exc).__name__}: {exc}"
            if ok:
                print(f"ok   {label}")
            else:
                stage_failures += 1
                ok_program = False
                print(f"FAIL {label}\n{output}")

        if ok_program and fsh is not None and "vert" in sources and "frag" in sources:
            with tempfile.TemporaryDirectory(prefix="hsn-link-") as td:
                vert = pathlib.Path(td) / "program.vert"
                frag = pathlib.Path(td) / "program.frag"
                vert.write_text(sources["vert"], encoding="utf-8")
                frag.write_text(sources["frag"], encoding="utf-8")
                ok, output = run_glslang(args.glslang, ["-l", str(vert), str(frag)])
            if not ok:
                link_failures += 1
                print(f"FAIL link {vsh.stem}\n{output}")

    print(f"\n{checked - stage_failures}/{checked} stages passed, {link_failures} link failures")
    return 1 if stage_failures or link_failures else 0


if __name__ == "__main__":
    sys.exit(main())
