"""Uploads the Mythical skins' themed gun models and their pictures through tools/upload_texture.py.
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
# The Pixel Invader's gun cube (Alan's go, 2026-12-09). Its normal picture is flat, so none is uploaded. The skin
# itself is the skin-motion lane's upload (config/skin-shapes.json). File: .planning/skins/pixel-invader/roblox/export.py.
PIXEL = SKINS / "pixel-invader"
FILES += [
    ("pixel-invader-cube", PIXEL / "roblox/cube.fbx", True),
    ("pixel-invader-cube-color", PIXEL / "gun/cube-color.png", False),
    ("pixel-invader-cube-glow", PIXEL / "gun/cube-glow.png", False),
]
# The UFO's ray gun (Alan's go, 2026-12-09): one model a weapon weight (the collar stays socket-sized while the barrel
# grows) and four pictures, the steel's metal and roughness among them. Files: .planning/skins/ufo/gun/export.py.
UFO = SKINS / "ufo/gun"
FILES += [(f"ufo-ray-gun-{size}", UFO / f"roblox/ray-gun-{size}.fbx", True) for size in ("light", "medium", "heavy")]
FILES += [(f"ufo-ray-gun-{name}", UFO / f"ray-{name}.png", False) for name in ("color", "glow", "metal", "rough")]
# The Crystal Jet's jewel and the Phantom's lantern (Alan's yes to both, 2026-12-10): one model each, scaled by the
# weapon's weight in the game, and two pictures each. Files: .planning/skins/export_hung_guns.py.
FILES += [
    ("crystal-jet-jewel", SKINS / "crystal-jet/gun/roblox/jewel.fbx", True),
    ("crystal-jet-jewel-color", SKINS / "crystal-jet/gun/color.png", False),
    ("crystal-jet-jewel-glow", SKINS / "crystal-jet/gun/glow.png", False),
    ("phantom-lantern", SKINS / "phantom/gun/roblox/lantern.fbx", True),
    ("phantom-lantern-color", SKINS / "phantom/gun/lantern/color.png", False),
    ("phantom-lantern-glow", SKINS / "phantom/gun/lantern/glow.png", False),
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
