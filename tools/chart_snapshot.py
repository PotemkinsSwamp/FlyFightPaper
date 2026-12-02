"""Save Roblox's public chart lists once a day (charts research, Alan's go 2026-12-01).

Writes .planning/charts/YYYY-MM-DD.json: every chart (Top Trending, Up-and-Coming, Top Revisited, ...) for PC and
phone, all countries and US, with each game's place and player count, plus each game's created date, visits and
favourites from Roblox's public games API. Public endpoints only, no key, no account. Run it any time: a day already
saved is skipped. Stops saving after END (two weeks of data).
"""
import datetime, json, pathlib, sys, time, uuid
import requests

END = datetime.date(2026, 12, 15)
OUT = pathlib.Path(__file__).resolve().parent.parent / ".planning" / "charts"
VIEWS = [(d, c) for d in ("computer", "phone") for c in ("all", "us")]
S = requests.Session()
S.headers["User-Agent"] = "chart-snapshot/1.0"
# Norton re-signs secure traffic with its own certificate (lessons.md): trust Python's list plus Norton's.
NORTON = pathlib.Path(r"C:\ProgramData\Norton\Antivirus\wscert.pem")
if NORTON.exists():
    import certifi, tempfile
    bundle = pathlib.Path(tempfile.gettempdir()) / "chart_snapshot_ca.pem"
    bundle.write_text(pathlib.Path(certifi.where()).read_text() + "\n" + NORTON.read_text())
    S.verify = str(bundle)


def get(url, **params):
    for wait in (0, 5, 20, 60):
        time.sleep(wait)
        try:
            r = S.get(url, params=params, timeout=30)
            if r.status_code == 200:
                return r.json()
        except requests.RequestException:
            pass
    raise RuntimeError(f"failed: {url} {params}")


def charts(device, country):
    out, token = {}, ""
    for _ in range(20):  # ponytail: ~6 pages today; 20 is a runaway guard
        p = {"sessionId": str(uuid.uuid4()), "device": device, "country": country}
        if token:
            p["sortsPageToken"] = token
        j = get("https://apis.roblox.com/explore-api/v1/get-sorts", **p)
        for s in j.get("sorts", []):
            if s.get("games"):
                out[s["sortId"]] = [
                    {"rank": i + 1, "universeId": g["universeId"], "name": g.get("name"),
                     "playing": g.get("playerCount"), "up": g.get("totalUpVotes"), "down": g.get("totalDownVotes"),
                     "genre": g.get("genreL1"), "sponsored": g.get("isSponsored")}
                    for i, g in enumerate(s["games"])]
        token = j.get("nextSortsPageToken")
        if not token:
            break
    return out


def details(ids):
    out = {}
    for i in range(0, len(ids), 50):
        batch = ",".join(str(x) for x in ids[i:i + 50])
        for g in get("https://games.roblox.com/v1/games", universeIds=batch).get("data", []):
            out[g["id"]] = {k: g.get(k) for k in ("name", "created", "updated", "visits", "playing",
                                                   "favoritedCount", "maxPlayers", "genre_l1")}
            out[g["id"]]["creator"] = (g.get("creator") or {}).get("name")
    return out


def main():
    today = datetime.date.today()
    if today > END:
        print(f"done: two weeks saved (END {END}); nothing to do")
        return
    path = OUT / f"{today}.json"
    if path.exists():
        print(f"already saved {path.name}")
        return
    snap = {"taken": datetime.datetime.now().astimezone().isoformat(timespec="seconds"), "views": {}}
    for d, c in VIEWS:
        snap["views"][f"{d}/{c}"] = charts(d, c)
    ids = sorted({g["universeId"] for v in snap["views"].values() for s in v.values() for g in s})
    snap["games"] = details(ids)
    OUT.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(snap, separators=(",", ":")), encoding="utf-8")
    n = sum(len(v) for v in snap["views"].values())
    print(f"saved {path.name}: {n} chart lists, {len(ids)} games, {len(list(OUT.glob('*.json')))} days so far")


if __name__ == "__main__":
    try:
        main()
    except Exception as e:  # the daily task reports this line
        print(f"FAILED: {e}")
        sys.exit(1)
