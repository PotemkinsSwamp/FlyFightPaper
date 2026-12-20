"""Reads the beta's telemetry back from Roblox's analytics (docs/plan/TELEMETRY-PLAN.md, step 4): one custom event,
split by its labels, over the last N days, printed as a small table.

  python tools/read_telemetry.py UNIVERSE_ID EVENT [DAYS]
  python tools/read_telemetry.py 10771424231 PaperShort 7

Needs an Open Cloud key with `universe.analytics:read` for that game in .env as ROBLOX_ANALYTICS_API (else ROBLOX_API
is tried). Never prints the key. Roblox fills the numbers about a day after the events; Studio sends none."""
import sys, time
from datetime import datetime, timedelta, timezone
from pathlib import Path
import requests

ROOT = Path(__file__).resolve().parent.parent
settings = {k.strip(): v.strip().strip('"') for k, v in (line.split("=", 1) for line in (ROOT / ".env").read_text().splitlines() if "=" in line)}
key = (settings.get("ROBLOX_ANALYTICS_API") or settings.get("ROBLOX_API", "")).strip()
universe, event = sys.argv[1], sys.argv[2]
days = int(sys.argv[3]) if len(sys.argv) > 3 else 7
end = datetime.now(timezone.utc).replace(microsecond=0)
body = {"metric": "CustomEventSumValue", "granularity": "None",
        "startTime": (end - timedelta(days=days)).isoformat().replace("+00:00", "Z"), "endTime": end.isoformat().replace("+00:00", "Z"),
        "breakdown": ["CustomField1", "CustomField2", "CustomField3"],
        "filter": [{"dimension": "CustomEventName", "values": [event], "operation": "In"}]}
session = requests.Session()
session.headers["x-api-key"] = key
base = "https://apis.roblox.com/analytics-query-api/"
reply = session.post(f"{base}v1/universes/{universe}/metrics", json=body, timeout=60)
for _ in range(30):  # a long query answers 202 with a path to ask again
    if reply.status_code != 202 and not (reply.ok and reply.json().get("done") is False):
        break
    time.sleep(2)
    reply = session.get(base + reply.json()["path"], timeout=60)
if not reply.ok:
    raise SystemExit(f"Roblox said {reply.status_code}: {reply.text[:300]}")
values = reply.json().get("response", reply.json()).get("values", [])
rows = []
for series in values:
    labels = " | ".join(b.get("value", "") for b in series.get("breakdowns", []) if b.get("value"))
    total = sum(float(p.get("value", 0)) for p in series.get("dataPoints", []))
    rows.append((total, labels or "(no labels)"))
for total, labels in sorted(rows, reverse=True):
    print(f"{total:>12,.1f}  {labels}")
print(f"{event}: {len(rows)} label groups, last {days} days" if rows else f"{event}: nothing yet (last {days} days)")
