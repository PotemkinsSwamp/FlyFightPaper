"""Old against new for one big trail, in FFP Test's Edit, no Play (2026-12-23, first used for Doodle Line):
    python .planning/engine-research/trail-compare.py STUDIO_ID KIND NEW_FILE fly      both fly side by side: old left, new right
    python .planning/engine-research/trail-compare.py STUDIO_ID KIND NEW_FILE cost     what one costs (about 50 s)
    python .planning/engine-research/trail-compare.py STUDIO_ID KIND NEW_FILE clear    stop the flight and tidy up
KIND: the effect's name in config/trails.json (pencil, rocket_smoke, pixel_burst). NEW_FILE: the changed LegendaryTrailEffects.luau,
RocketSmoke.luau or MythicalTrailEffects.luau, under its own name. The old one is what FFP Test has."""
import json, os, subprocess, sys, tempfile
from pathlib import Path
here = Path(__file__).parent
studio, kind, new, what = sys.argv[1:]
if what == "clear":
    code = 'for _,d in workspace.CurrentCamera:GetChildren() do if d.Name=="TrailCompare" then d:Destroy() end end for _,d in game.StarterPlayer.StarterPlayerScripts.FlyFightPaper:GetChildren() do if d.Name=="LTEnew" or d.Name=="LTEpart" then d:Destroy() end end return "cleared"'
else:
    text = Path(new).read_text(encoding="utf8")
    n = 1
    while "]" + "=" * n + "]" in text: n += 1
    code = (here / {"fly": "trail-side-by-side.lua", "cost": "trail-old-new-cost.lua"}[what]).read_text(encoding="utf8")
    code = code.replace("@@KIND@@", kind).replace("@@STEM@@", Path(new).stem).replace("@@NEW@@", "[" + "=" * n + "[\n" + text + "]" + "=" * n + "]")
file = Path(tempfile.gettempdir()) / "trail-compare.lua"
file.write_text(code, encoding="utf8")
subprocess.run([sys.executable, str(here.parent.parent / "tools/studio_cli.py"), "execute_luau", json.dumps({"studio_id": studio, "datamodel_type": "Edit", "code": str(file)})], env={**os.environ, "T": "120"})
file.unlink()
