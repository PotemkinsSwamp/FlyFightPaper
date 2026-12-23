"""When was First Fold last saved, and which version is published? Read-only (Open Cloud, the ROBLOX_API key; never printed).

    python tools/place_versions.py        the newest saves and the newest published version, in this PC's time
                                         (another game: its place id after it; FFP Test is 134748327517583)
"""
from datetime import datetime
from pathlib import Path
import sys
import requests

PLACE = int(sys.argv[1]) if len(sys.argv) > 1 else 132768925825316
env = (Path(__file__).resolve().parents[1] / ".env").read_text().splitlines()
key = next(line.partition("=")[2].strip().strip("\"'") for line in env if line.startswith("ROBLOX_API"))
versions, token = [], ""
while len(versions) < 500 and not any(v.get("published") for v in versions):
    page = requests.get(f"https://apis.roblox.com/assets/v1/assets/{PLACE}/versions", headers={"x-api-key": key}, timeout=20,
                        params={"maxPageSize": 50, **({"pageToken": token} if token else {})})
    page.raise_for_status()
    versions += page.json().get("assetVersions", [])
    token = page.json().get("nextPageToken", "")
    if not token: break


def line(v):
    when = datetime.fromisoformat(v["createTime"].replace("Z", "+00:00")).astimezone()
    return f"{v['path'].rsplit('/', 1)[1]}  {when:%Y-%m-%d %H:%M}"


print("newest saves:", *map(line, versions[:5]), sep="\n  ")
live = next((v for v in versions if v.get("published")), None)
print("published:", line(live) if live else "none in the last 500 versions")
