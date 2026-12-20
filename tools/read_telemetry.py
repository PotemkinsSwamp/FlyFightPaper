"""Reads the beta's telemetry back from Roblox's analytics (docs/plan/TELEMETRY-PLAN.md, step 4): one custom event,
split by its labels, over the last N days, printed as a small table.

  python tools/read_telemetry.py UNIVERSE_ID EVENT [DAYS]
  python tools/read_telemetry.py 10771424231 PaperShort 7
  python tools/read_telemetry.py 10771424231 --all 14     every record the code sends: has it ever arrived?

Needs an Open Cloud key with `universe.analytics:read` for that game in .env as ROBLOX_ANALYTICS_API (else ROBLOX_API
is tried). Never prints the key. Roblox fills the numbers about a day after the events; Studio sends none."""
import re, sys, time
from datetime import datetime, timedelta, timezone
from pathlib import Path
import requests

ROOT = Path(__file__).resolve().parent.parent
settings = {k.strip(): v.strip().strip('"') for k, v in (line.split("=", 1) for line in (ROOT / ".env").read_text().splitlines() if "=" in line)}
key = (settings.get("ROBLOX_ANALYTICS_API") or settings.get("ROBLOX_API", "")).strip()
universe, event = sys.argv[1], sys.argv[2]
days = int(sys.argv[3]) if len(sys.argv) > 3 else 7
end = datetime.now(timezone.utc).replace(microsecond=0)
span = {"startTime": (end - timedelta(days=days)).isoformat().replace("+00:00", "Z"), "endTime": end.isoformat().replace("+00:00", "Z")}
session = requests.Session()
session.headers["x-api-key"] = key
base = "https://apis.roblox.com/analytics-query-api/"


def ask(what, body):
    reply = session.post(f"{base}v1/universes/{universe}/{what}", json=body | span, timeout=60)
    for _ in range(30):  # a long query answers 202 with a path to ask again
        if reply.status_code != 202 and not (reply.ok and reply.json().get("done") is False):
            break
        time.sleep(2)
        reply = session.get(base + reply.json()["path"], timeout=60)
    if not reply.ok:
        raise SystemExit(f"Roblox said {reply.status_code}: {reply.text[:300]}")
    return reply.json().get("response", reply.json()).get("values", [])


if event == "--all":
    code = "\n".join(f.read_text(encoding="utf-8") for f in (ROOT / "src/server").glob("*.luau"))
    # A record's name is the first word in quotes after the call, in a row sent by a loop, or in a reward's answer.
    sent = set(re.findall(r'(?:Telemetry\.event\(|LogCustomEvent,)[^"\n]*"(\w+)"', code))
    sent |= set(re.findall(r'\{ "([A-Z]\w+)", \w+[.: ]', code)) | set(re.findall(r'return "([A-Z]\w+)", [^\n]*, "\w+ ', code))
    here = {v["value"] for d in ask("dimension-values", {"metric": "CustomEventSumValue", "dimensions": ["CustomEventName"]}) for v in d["values"]}
    sent |= {name for name in here if f'"{name}"' in code}
    for title, names in (("Arrived", here & sent), ("In the code, never arrived", sent - here), ("Arrived, name not found in the code", here - sent)):
        print(f"{title} ({len(names)}): {', '.join(sorted(names)) or 'none'}")
    total = lambda series: sum(float(p.get("value", 0)) for p in series.get("dataPoints", []))
    days_in = [p["time"][:10] for series in ask("metrics", {"metric": "CustomEventCount", "granularity": "OneDay", "breakdown": [],
               "filter": [{"dimension": "CustomEventName", "values": ["LeftGame"], "operation": "In"}]}) for p in series["dataPoints"] if p.get("value")]
    print(f"Newest day Roblox has filled in: {max(days_in, default='none')} (two days behind on 2026-12-19: a younger record can't show yet)")
    for metric, name, split in (("FunnelUserTotalCount", "FunnelName", "FunnelStep"), ("EconomyTransactionAmount", "CurrencyType", "TransactionType")):
        for d in ask("dimension-values", {"metric": metric, "dimensions": [name]}):
            for each in d["values"]:
                steps = ask("metrics", {"metric": metric, "granularity": "None", "breakdown": [split], "filter": [{"dimension": name, "values": [each["value"]], "operation": "In"}]})
                print(f"{each['value']}: " + ", ".join(f"{(b := s['breakdowns'][0]).get('displayValue') or b['value']} {total(s):,.0f}" for s in steps))
    raise SystemExit
values = ask("metrics", {"metric": "CustomEventSumValue", "granularity": "None", "breakdown": ["CustomField1", "CustomField2", "CustomField3"],
                         "filter": [{"dimension": "CustomEventName", "values": [event], "operation": "In"}]})
rows = []
for series in values:
    labels = " | ".join(b.get("value", "") for b in series.get("breakdowns", []) if b.get("value") and "NO_VALUE" not in b["value"])
    total = sum(float(p.get("value", 0)) for p in series.get("dataPoints", []))
    rows.append((total, labels or "(no labels)"))
for total, labels in sorted(rows, reverse=True):
    print(f"{total:>12,.1f}  {labels}")
print(f"{event}: {len(rows)} label groups, last {days} days" if rows else f"{event}: nothing yet (last {days} days)")
