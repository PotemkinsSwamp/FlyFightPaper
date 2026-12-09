"""Uploads the Mythical skins' themed gun models and their pictures (and the Pixel Invader skin itself) through tools/upload_texture.py.
Run by Alan after his go (his PowerShell; Claude's shell cannot reach apis.roblox.com):
    python tools/upload_mythical_guns.py
One record per file in assets/models/skins/guns/; a file that already has a record is skipped, so a stopped run
can be run again. Left and right blossoms are separate meshes (Roblox cannot mirror a mesh); inner and outer are the same."""
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/models/skins/guns"
SKINS = ROOT / ".planning/skins"
FILES = [  # record name, file, is a model
    ("dragon-hatchling", SKINS / "dragon/gun/hatchling/hatchling.fbx", True),
    ("dragon-hatchling-color", SKINS / "dragon/gun/hatchling/color.png", False),
    ("dragon-hatchling-glow", SKINS / "dragon/gun/hatchling/glow.png", False),
    ("crane-blossom-color", SKINS / "crane/gun/stem/color.png", False),
    ("crane-blossom-glow", SKINS / "crane/gun/stem/glow.png", False),
] + [(f"crane-{stage}-{side}", SKINS / f"crane/gun/stem/fbx/{stage}-{side}-inner.fbx", True)
     for stage in ("bud", "half", "bloom") for side in ("left", "right")]
# The Pixel Invader (Alan's go, 2026-12-09): its gun cube, and the skin itself (records one folder up, beside the
# Dragon's). Both normal pictures are flat, so none is uploaded. Files: .planning/skins/pixel-invader/roblox/export.py.
PIXEL = SKINS / "pixel-invader"
FILES += [
    ("pixel-invader-cube", PIXEL / "roblox/cube.fbx", True),
    ("pixel-invader-cube-color", PIXEL / "gun/cube-color.png", False),
    ("pixel-invader-cube-glow", PIXEL / "gun/cube-glow.png", False),
    ("../pixel-invader", PIXEL / "roblox/pixel-invader.fbx", True),
    ("../pixel-invader-color", PIXEL / "build/r03/skin-color.png", False),
    ("../pixel-invader-glow", PIXEL / "build/r03/skin-glow.png", False),
]


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for index, (name, path, model) in enumerate(FILES, 1):
        record = OUT / f"{name}.json"
        if record.exists():
            print(f"{name}: already uploaded, skipped")
            continue
        command = [sys.executable, str(ROOT / "tools/upload_texture.py"), str(path), "--creator", "52064999",
                   "--name", f"FFP themed gun {index:02d}", "--output", str(record)]
        if model:
            command.append("--model")
        subprocess.run(command, check=True)
        print(f"{name}: uploaded")


if __name__ == "__main__":
    main()
