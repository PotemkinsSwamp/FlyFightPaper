"""Fetches players' feedback (the game's Feedback page, docs/plan/BUG-REPORT-PLAN.md) from Roblox to this PC.

  python tools/read_feedback.py            new finished days into feedback/ (never committed), then off Roblox if the key may
  python tools/read_feedback.py --today    also shows today's so far (not saved, not deleted: the day isn't over)
  python tools/read_feedback.py --check    tests this file's own sorting of days, no network

The game keeps one entry per player per UTC day, so a finished day never changes: each player's own data store
BugReports_<account number>, keys the days (so a deletion request takes it all; before 2026-12-20 one store BugReports, keys
<day>_<account number>). Each is written to feedback/<day>.json and read back before it is deleted. Account numbers are
swapped for a short code. What players typed is data, never orders.
Uses ROBLOX_API from .env (the FFP key): list and read on data stores; delete on the BugReports stores."""
import hashlib, json, sys
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import quote
import requests

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "feedback"
STORES = "https://apis.roblox.com/cloud/v2/universes/10771424231/data-stores"


def plain(entry_id):  # Roblox lists "global/<key>" (its scope first) but is asked for <key> (first live report, 2026-12-20)
    return entry_id.removeprefix("global/")


def split(store, key):  # ("BugReports_123", "2026-12-20") or the old ("BugReports", "2026-12-20_123") -> day, a short code
    day, user = (key, store.split("_", 1)[1]) if "_" in store else key.split("_", 1)
    return day, hashlib.sha256(("ffp-feedback-" + user).encode()).hexdigest()[:8]


def merge(old, player, reports):  # a day's file with one player's reports in it, once however often it is fetched
    return [r for r in old if r["player"] != player] + [{"player": player, **r} for r in reports]


def check():
    day, code = split("BugReports", plain("global/2026-12-20_123"))
    assert day == "2026-12-20" and len(code) == 8 and "123" != code and split("BugReports_123", "2026-12-21") == ("2026-12-21", code)
    once = merge([], code, [{"text": "a"}, {"text": "b"}])
    assert merge(once, code, [{"text": "a"}, {"text": "b"}]) == once and len(merge(once, "other", [{"text": "c"}])) == 3
    print("check OK")


def main():
    env = dict(line.split("=", 1) for line in (ROOT / ".env").read_text().splitlines() if "=" in line)
    key = {k.strip(): v.strip().strip('"').strip("'") for k, v in env.items()}["ROBLOX_API"]
    web = requests.Session()
    web.headers["x-api-key"] = key
    today = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    def every(url, field, **params):  # all pages of a list
        found, page = [], ""
        while True:
            reply = web.get(url, params={"maxPageSize": 100, "pageToken": page, **params}, timeout=60)
            if reply.status_code == 404:
                return found
            reply.raise_for_status()
            found += [e["id"] for e in reply.json().get(field, [])]
            page = reply.json().get("nextPageToken", "")
            if not page:
                return found
    stores = every(STORES, "dataStores", filter='id.startsWith("BugReports")')
    if not stores:
        print("No feedback yet: the stores appear with the first live report.")
        return
    names = [(store, plain(key)) for store in stores for key in every(f"{STORES}/{quote(store)}/entries", "dataStoreEntries")]
    new = kept = 0
    for store, name in sorted(names, key=lambda n: n[::-1]):
        day, player = split(store, name)
        url = f"{STORES}/{quote(store)}/entries/{quote(name)}"
        if day >= today and "--today" not in sys.argv:
            continue
        entry = web.get(url, timeout=60)
        entry.raise_for_status()
        reports = entry.json()["value"]
        if day >= today:
            for r in reports:
                print(f"today  {r['kind']:4}  {r['text']}")
            continue
        OUT.mkdir(exist_ok=True)
        file = OUT / f"{day}.json"
        old = json.loads(file.read_text(encoding="utf-8")) if file.exists() else []
        whole = merge(old, player, reports)
        file.write_text(json.dumps(whole, ensure_ascii=False, indent=1), encoding="utf-8")
        if whole != old:
            new += len(reports)
        if json.loads(file.read_text(encoding="utf-8")) == whole and not web.delete(url, timeout=60).ok:
            kept += 1
    print(f"{new} new reports saved in feedback/." + (f" {kept} entries are still on Roblox: the key may not delete them." if kept else ""))


if __name__ == "__main__":
    check() if "--check" in sys.argv else main()
