"""Measure one new whole-shape skin in Studio's Edit (tools/skin_sizes.lua per body, tools/skin_undersides.lua once)
and merge the rows into config/skin-sizes.json and config/skin-undersides.json.
  python measure_skin.py STUDIO_ID SKIN_ID REPO"""
import json, os, re, subprocess, sys
from pathlib import Path

studio, skin, repo = sys.argv[1], sys.argv[2], Path(sys.argv[3])
here = Path(__file__).resolve().parent
env = dict(os.environ, FULL="1", T="400")


def run(source):
    tmp = here / "measure_tmp.lua"; tmp.write_text(source, encoding="utf-8")
    args = json.dumps({"studio_id": studio, "datamodel_type": "Edit", "code": str(tmp)})
    out = subprocess.run([sys.executable, str(repo / "tools/studio_cli.py"), "execute_luau", args], capture_output=True, text=True, env=env, cwd=repo).stdout
    start = out.find("{")
    if start < 0: raise SystemExit("no JSON back:\n" + out[:1500])
    return json.loads(out[start:out.rfind("}") + 1])


def setting(source, name, value):
    new, n = re.subn(rf"(?m)^local {name} = .*$", f"local {name} = {value}", source, count=1)
    assert n == 1, name
    return new


sizes_path = repo / "config/skin-sizes.json"; sizes = json.loads(sizes_path.read_text(encoding="utf-8"))
bodies = list(sizes["skins"]["dragon"].keys())
lua = (repo / "tools/skin_sizes.lua").read_text(encoding="utf-8")
rows = {}
for body in bodies:
    got = run(setting(setting(lua, "BODY", f'"{body}"'), "SKINS", f'{{ "{skin}" }}'))
    rows[body] = got["sizes"][skin][body]
    print(body, json.dumps(rows[body]["wings"]), "shares", json.dumps(got["shares"])[:300], flush=True)
sizes["skins"][skin] = rows
sizes_path.write_text(json.dumps(sizes, indent=2) + "\n", encoding="utf-8")

under_path = repo / "config/skin-undersides.json"; under = json.loads(under_path.read_text(encoding="utf-8"))
got = run(setting((repo / "tools/skin_undersides.lua").read_text(encoding="utf-8"), "SKINS", f'{{ "{skin}" }}'))
under["skins"][skin] = got["skins"][skin]
under_path.write_text(json.dumps(under, indent=1) + "\n", encoding="utf-8")
print("underside", json.dumps(got["skins"][skin])[:300])
