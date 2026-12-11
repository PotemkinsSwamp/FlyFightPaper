"""Run Luau files in the Studio Play. Args: STUDIO_ID then pairs SIDE FILE ..."""
import json, subprocess, sys

root = "D:/FlyFightPaper"
studio, rest = sys.argv[1], sys.argv[2:]
for side, path in zip(rest[::2], rest[1::2]):
    args = dict(studio_id=studio, datamodel_type=side, code=path)
    done = subprocess.run([sys.executable, root + "/tools/studio_cli.py", "execute_luau", json.dumps(args)], text=True, capture_output=True)
    print(side, path.rsplit("/", 1)[-1], "->", (done.stdout or done.stderr).strip()[:1500])
