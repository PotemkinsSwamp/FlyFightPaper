"""Reads the match records (src/server/MatchRecord.luau; docs/plan/TELEMETRY-PLAN.md "The match record") and says what looks
too strong, and where players get stuck.

  python tools/read_matches.py              fetch the new matches from the live game into match-records/, then the report
  python tools/read_matches.py --bots       fights with bots count too (more numbers, weaker proof: bots fly as told)
  python tools/read_matches.py --file F     a report on one saved record or a list of them (Studio's MatchRecord attribute)
  python tools/read_matches.py --since 2026-12-21   only matches from that day on (after a balance change)
  python tools/read_matches.py --check      tests this file's own sums, no network

Only reads: nothing on Roblox is changed or deleted. Uses ROBLOX_API from .env (list and read on data stores)."""
import itertools, json, math, sys, time
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from urllib.parse import quote

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "match-records"
STORE = "https://apis.roblox.com/cloud/v2/universes/10771424231/data-stores/MatchRecords/entries"
FIGHTS, PILOTS = 100, 10  # fewer fights or different people than this prove nothing
GAP, SURE = 0.05, 3.0  # "look at this": at least 5 points off what skill predicts, and 3 standard errors (dozens of rows are tested at once)
RATING = json.loads((ROOT / "config/gameplay.json").read_text(encoding="utf-8"))["bots"]["rating"]
SCALE = RATING["scale"]


def fetch():
    import requests
    env = dict(line.split("=", 1) for line in (ROOT / ".env").read_text().splitlines() if "=" in line)
    web = requests.Session()
    web.headers["x-api-key"] = {k.strip(): v.strip().strip('"').strip("'") for k, v in env.items()}["ROBLOX_API"]
    names, page = [], ""
    while True:
        reply = web.get(STORE, params={"maxPageSize": 100, "pageToken": page}, timeout=60)
        if reply.status_code == 404:
            return print("No match records yet: the store appears with the first live match.")
        reply.raise_for_status()
        names += [e["id"].removeprefix("global/") for e in reply.json().get("dataStoreEntries", [])]
        page = reply.json().get("nextPageToken", "")
        if not page:
            break
    OUT.mkdir(exist_ok=True)
    new = [n for n in names if not (OUT / f"{n}.json").exists()]

    def keep(name):
        for wait in (2, 5, 15, 30, 0):  # Roblox allows only so many reads a minute (429)
            entry = web.get(f"{STORE}/{quote(name)}", timeout=60)
            if entry.status_code != 429:
                break
            time.sleep(wait)
        entry.raise_for_status()
        (OUT / f"{name}.json").write_text(json.dumps(entry.json()["value"]), encoding="utf-8")
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(keep, new))
    print(f"{len(new)} new matches fetched, {len(names)} on Roblox.")


def things(plane):  # everything aboard one plane that could be too strong, alone and in pairs
    guns, boost = plane.get("guns") or [], plane.get("booster") or "no booster"
    one = {("weapon", g) for g in guns} | {(slot, plane[slot]) for slot in ("body", "nose", "wings", "tail")} | {("booster", boost)}
    pairs = {("two weapons", " + ".join(p)) for p in itertools.combinations(sorted(guns), 2)}
    pairs |= {("weapon + body", f"{g} + {plane['body']}") for g in guns} | {("weapon + booster", f"{g} + {boost}") for g in guns}
    pairs |= {("body + booster", f"{plane['body']} + {boost}"), ("body + wings", f"{plane['body']} + {plane['wings']}")}
    return one | pairs | ({("skin", plane["skin"])} if plane.get("skin") else set())


def ways(pilot):  # what a pilot brings besides the plane
    return {("played with", pilot["input"])} if pilot.get("input") else set()


class Tally:  # fights with a thing on one side only: how often that side won, against what the ratings said
    def __init__(self):
        self.won = self.said = self.spread = self.n = 0
        self.who = set()

    def add(self, won, expected, who):
        self.n += 1
        self.won += won
        self.said += expected
        self.spread += expected * (1 - expected)
        self.who.add(who)

    def verdict(self):
        gap = (self.won - self.said) / self.n
        sure = abs(self.won - self.said) / math.sqrt(self.spread or 1)
        if self.n < FIGHTS or len(self.who) < PILOTS:
            return "too few"
        return ("LOOK: too strong?" if gap > 0 else "LOOK: too weak?") if abs(gap) >= GAP and sure >= SURE else "fine"


def expected(mine, theirs):  # shared/PilotRating's: how likely `mine` was to win
    return 1 / (1 + 10 ** ((theirs - mine) / SCALE))


def duels(matches, bots):
    table = defaultdict(Tally)
    for number, m in enumerate(matches):
        pilots = m["pilots"]
        for f in m.get("folds") or []:
            if not f.get("b"):
                continue
            win, lose = pilots[f["b"] - 1], pilots[f["v"] - 1]
            if not bots and (win.get("bot") or lose.get("bot")) or win.get("test") or lose.get("test"):
                continue
            a, b = win["planes"][f["bp"] - 1], lose["planes"][f["vp"] - 1]
            if a.get("test") or b.get("test"):
                continue
            chance = expected(win.get("rating") or 1000, lose.get("rating") or 1000)
            mine, theirs = things(a) | ways(win), things(b) | ways(lose)
            name = lambda p, i: p.get("who") or f"bot {number} {i}"
            for t in mine - theirs:
                table[t].add(1, chance, name(win, f["b"]))
            for t in theirs - mine:
                table[t].add(0, 1 - chance, name(lose, f["v"]))
    return table


def levels(matches):  # {level 0 to 5: [won, fights, who]}: people against bots of about their own level, outside beginner rooms (made easier)
    table = defaultdict(lambda: [0, 0, set()])
    for m in matches:
        for f in m.get("folds") or [] if m.get("room") != "rookie" else []:
            if not f.get("b"):
                continue
            win, lose = m["pilots"][f["b"] - 1], m["pilots"][f["v"] - 1]
            one, bot = (lose, win) if win.get("bot") else (win, lose)
            if one.get("bot") or one.get("test") or bot.get("skill") is None:
                continue
            level = min(5, max(0, 1 + ((one.get("rating") or RATING["start"]) - RATING["start"]) / RATING["points_per_level"]))
            if abs(level - bot["skill"]) <= 0.75:
                row = table[int(level + 0.5)]
                row[0] += one is win
                row[1] += 1
                row[2].add(one.get("who"))
    return table


def percent(part, whole):
    return f"{100 * part / whole:.0f}%" if whole else "-"


def report(matches, bots):
    people = [p for m in matches for p in m["pilots"] if not p.get("bot") and not p.get("test")]
    print(f"\n{len(matches)} matches, {len(people)} seats flown by people, {len({p.get('who') for p in people})} different visits")
    if not people:
        return
    print("\nBOTS BY LEVEL: fights people won against bots of about their own level (0 easiest, 5 above the aces)")
    for level, (won, n, who) in sorted(levels(matches).items()):
        print(f"  level {level}: {percent(won, n):>4} of {n} fights, {len(who)} people; wanted {RATING['wins'][level]:.0%}{'' if n >= 300 and len(who) >= 30 else '  (too few to change anything: 300 fights, 30 people)'}")
    table = duels(matches, bots)
    print(f"\nTOO STRONG? Fights {'of everyone, bots too' if bots else 'between people'} where only one side had it. 'skill said' = how often these pilots should have won.")
    print(f"  {'':44}{'fights':>7}{'people':>8}{'won':>6}{'skill said':>12}")
    for kind in ("weapon", "body", "nose", "wings", "tail", "booster", "two weapons", "weapon + body", "weapon + booster", "body + booster", "body + wings", "skin", "played with"):
        rows = sorted(((name, t) for (k, name), t in table.items() if k == kind), key=lambda r: (r[1].verdict() == "too few", -(r[1].won - r[1].said) / r[1].n))
        hidden = [r for r in rows if "+" in kind or kind in ("two weapons", "skin") if r[1].verdict() == "too few"]
        for name, t in rows:
            if (name, t) not in hidden:
                print(f"  {kind + ': ' + name:44}{t.n:>7}{len(t.who):>8}{percent(t.won, t.n):>6}{percent(t.said, t.n):>12}  {t.verdict()}")
        if hidden:
            print(f"  {kind}: {len(hidden)} more with too few fights")

    guns = defaultdict(lambda: defaultdict(float))
    for p in people:
        for plane in p["planes"]:
            for gun in set(plane.get("guns") or []):
                copies = plane["guns"].count(gun)
                guns[gun]["s"] += (plane.get("s") or 0) * copies
                for what in ("shots", "hits", "dmg"):
                    guns[gun][what] += (plane.get(what) or {}).get(gun, 0)
    print("\nEACH GUN, people only (a gun carried twice counts twice)")
    for gun, g in sorted(guns.items(), key=lambda r: -r[1]["dmg"] / max(r[1]["s"], 1)):
        print(f"  {gun:12}{g['s'] / 60:>7.0f} min  {g['dmg'] / max(g['s'] / 60, 1e-9):>6.0f} damage a minute  {percent(g['hits'], g['shots']):>5} of shots hit")

    folds = [(m, f) for m in matches for f in m.get("folds") or [] if not m["pilots"][f["v"] - 1].get("bot")]
    print(f"\nHOW PEOPLE WENT DOWN ({len(folds)} times)")
    causes = defaultdict(int)
    for _, f in folds:
        causes[f"{f['how']}: {f['w']}" if f["how"] == "weapon" and f.get("w") else f["how"]] += 1
    for how, n in sorted(causes.items(), key=lambda r: -r[1]):
        print(f"  {how:30}{n:>5}  {percent(n, len(folds))}")
    for label, test in (("the folder had just boosted", lambda f: f.get("boost")), ("the eraser was locked on", lambda f: f.get("lock")), ("spitballs were stuck on them", lambda f: f.get("spit")),
                        ("a falling shot past its range", lambda f: f.get("far")), ("someone helped", lambda f: f.get("help")), ("within 10 s of taking off", lambda f: (f.get("air") or 99) < 10)):
        n = sum(1 for _, f in folds if test(f))
        print(f"  {label:30}{n:>5}  {percent(n, len(folds))}")

    hit = defaultdict(int)
    for m, f in folds:
        if f.get("into"):
            hit[f["into"] + (", out of Lift" if f.get("empty") else "")] += 1
    if hit:
        print("\nWHAT THEY CRASHED INTO")
        for what, n in sorted(hit.items(), key=lambda r: -r[1])[:15]:
            print(f"  {what:34}{n:>5}")

    runs = defaultdict(lambda: [0, 0])
    for m in matches:
        for got, rows in ((1, m.get("away") or []), (0, [f for f in m.get("folds") or [] if f.get("b")])):
            for r in rows:
                if not m["pilots"][r["v"] - 1].get("bot"):
                    for tried in r.get("run") or ["nothing"]:
                        runs[tried][0] += got
                        runs[tried][1] += 1
    print("\nGETTING AWAY once hit, people only, by what they tried")
    for tried, (got, n) in sorted(runs.items(), key=lambda r: -r[1][0] / r[1][1]):
        print(f"  {tried:30}{n:>5} chases  {percent(got, n):>5} got away{'' if n >= FIGHTS else '  (too few)'}")

    print("\nPOINTS, people only: where they come from, for winners and for everyone else")
    sides = {True: defaultdict(float), False: defaultdict(float)}
    for p in people:
        for source, n in (p.get("by") or {}).items():
            sides[bool(p.get("won"))][source] += n
    both = {s: sides[True][s] + sides[False][s] for s in {*sides[True], *sides[False]}}
    for source in sorted(both, key=lambda s: -both[s]):
        print(f"  {source:22}{percent(sides[True][source], sum(sides[True].values())):>6} of a winner's  {percent(sides[False][source], sum(sides[False].values())):>6} of the others'")

    print("\nPAPER EARNED A MATCH, people who finished (as the report card shows it, boosts included)")
    for line in paper_lines(people):
        print(line)

    print("\nHOW IT FELT, people only")
    total = sum(sum((p.get("st") or {}).values()) for p in people) or 1
    state = lambda name: sum((p.get("st") or {}).get(name, 0) for p in people)
    print(f"  flying {percent(state('FLYING'), total)}, at the desk {percent(state('DESK'), total)}, folded and waiting {percent(state('DESTROYED'), total)}")
    print(f"  of the flying, with no fight for 15 s: {percent(sum(p.get('quiet') or 0 for p in people), state('FLYING'))}")
    left = [p for p in people if (p.get("left") or {}).get("how") == "game"]
    print(f"  left the game mid-match: {len(left)} ({percent(len(left), len(people))})")
    last = defaultdict(int)
    for m in matches:
        for i, p in enumerate(m["pilots"], 1):
            if p in left:
                downs = [f for f in m.get("folds") or [] if f["v"] == i and 0 <= p["left"]["t"] - f["t"] <= 60]
                last[f"{len(downs)} times folded in the last minute"] += 1
    for what, n in sorted(last.items()):
        print(f"    {n} after being {what}")
    rooms = defaultdict(dict)
    for m in matches:
        rooms[m.get("server")][m.get("n")] = {p.get("who") for p in m["pilots"] if p.get("who") and not p.get("left")}
    stayed = [(len(here & room[n + 1]), len(here)) for room in rooms.values() for n, here in room.items() if n + 1 in room]
    if stayed:
        print(f"  played the next match too: {percent(sum(s for s, _ in stayed), sum(n for _, n in stayed))} (of those whose room had one)")
    new = [p for p in people if p.get("matches") == 0]
    if new:
        total_of = lambda p, k: sum(x.get(k) or 0 for x in p["planes"])  # (a pilot's own totals are written only if they stayed to the end)
        print(f"  first match ever: {len(new)} people, {percent(sum(1 for p in new if not total_of(p, 'folds')), len(new))} without a fold, {sum(total_of(p, 'deaths') for p in new) / len(new):.1f} times folded each")
        flown = sum((p.get("st") or {}).get("FLYING", 0) for p in new) / 60 or 1
        crashed = [f for m, f in folds if f["how"] == "crash" and m["pilots"][f["v"] - 1].get("matches") == 0]
        print(f"    left before its end: {percent(sum(1 for p in new if (p.get('left') or {}).get('how') == 'game'), len(new))}; crashes a minute of flying: {len(crashed) / flown:.2f};"
              f" walls hit and survived: {sum(p.get('bounces') or 0 for p in new)}")
    # The first desk's question (lesson now, or play): each new player's whole first match, in the versions that ask. Whoever took the lesson
    # leaves the room and comes back to a match, so a person counts as staying if any of their first matches was played to the end.
    asking = {m["version"] for m in matches for p in m["pilots"] if p.get("ask")}
    halves = {True: defaultdict(bool), False: defaultdict(bool)}
    halved = {p["who"] for m in matches for p in m["pilots"] if p.get("ask")}
    for m in matches:
        for p in m["pilots"]:
            if m["version"] in asking and p.get("who") and p.get("matches") == 0 and not p.get("test"):
                halves[p["who"] in halved][p["who"]] |= not p.get("left")
    for name, half in (("asked", True), ("not asked", False)):
        if halves[half]:
            print(f"    {name} at the first desk: {len(halves[half])}, played a first match to the end: {percent(sum(halves[half].values()), len(halves[half]))}")
    for name, test in (("boosted", lambda p: any(x.get("boost") for x in p["planes"])), ("braked", lambda p: p.get("brake")), ("landed at a desk", lambda p: p.get("lands")), ("took a speed pickup", lambda p: p.get("pickups"))):
        print(f"  {name} at least once: {percent(sum(1 for p in people if test(p)), len(people))}")
    for device in sorted({p.get("device") or "?" for p in people}):
        rows = [p for p in people if (p.get("device") or "?") == device and p.get("fps")]
        if rows:
            rates = sorted(p["fps"] for p in rows)
            print(f"  {device}: {len(rows)} seats, frames a second: slowest quarter {rates[len(rows) // 4]}, middle {rates[len(rows) // 2]}, under 30: {percent(sum(1 for r in rates if r < 30), len(rows))};"
                  f" worst second {min(p['low'] for p in rows)}, ping {sum(p.get('ping') or 0 for p in rows) / len(rows):.0f}")
    still = [p["still"] for p in people if p.get("still")]
    if still:  # other planes standing still on the player's screen (Report.stills), and how smoothly the servers ran
        ran = [m["steps"] for m in matches if m.get("steps")]
        print(f"  other planes froze over 0.2 s: {percent(sum(1 for s in still if s['n']), len(still))} of seats, worst {max(s['one'] for s in still)} ms, all at once {max(s['all'] for s in still)} ms;"
              f" servers' worst second {min((s['low'] for s in ran), default='?')} steps of 60, longest step {max((s['long'] for s in ran), default='?')} ms")
    for name, held in (("with light mode", False), ("without it", True)):  # slow devices, half and half (LightMode until 2026-12-24)
        rows = [p for p in people if p.get("light") and p["light"]["on"] and p["light"].get("cpu") is None and bool(p["light"].get("held")) == held]
        if rows:
            before, after = (sorted(p["light"][k] for p in rows)[len(rows) // 2] for k in ("off", "on"))
            print(f"  light mode, slow devices {name}: {len(rows)} seats, middle frames a second {before} before they were found slow, {after} after; longest frame {max(p['light']['long'] for p in rows)} ms")
    timed = [p for p in people if (p.get("light") or {}).get("cpu")]  # LightMode's sum: phones over WEAK (1.75) start plain
    for low, high in ((0, 1.25), (1.25, 1.75), (1.75, 4), (4, 7), (7, 999)):
        rows = [p for p in timed if low <= p["light"]["cpu"] < high]
        if rows:
            middle = lambda k: sorted(p["light"][k] for p in rows if p["light"][k])
            print(f"  devices taking {low} to {high} ms over the sum: {len(rows)} seats; middle frames a second " + ", ".join(
                f"{word} {v[len(v) // 2]} ({len(v)})" for word, v in (("in the full room", middle("off")), ("in light mode", middle("on"))) if v))
    for low, high in ((0, 20), (20, 30), (30, 45), (45, 56), (56, 999)):  # does a slow picture spoil the aim, or send people away?
        rows = [p for p in new if p.get("fps") and low <= p["fps"] < high]
        shots, hits = (sum(sum((x.get(k) or {}).values()) for p in rows for x in p["planes"]) for k in ("shots", "hits"))
        if rows:
            print(f"    first matches at {low} to {high if high < 999 else 'any'} frames a second: {len(rows)}, {percent(hits, shots)} of shots hit, left early {percent(sum(1 for p in rows if p.get('left')), len(rows))}")


def paper_lines(people):  # the average and the middle earner, for everyone and by level
    bands = [("everyone", 0, 10**9), ("level 1-5", 1, 5), ("level 6-15", 6, 15), ("level 16-30", 16, 30), ("level 31+", 31, 10**9)]
    paid = [p for p in people if p.get("done") and p.get("paper") is not None]
    lines = []
    for name, low, high in bands:
        got = sorted(p["paper"] for p in paid if name == "everyone" or low <= (p.get("level") or 0) <= high)
        if got:
            lines.append(f"  {name:14}{len(got):>5} matches  average {sum(got) / len(got):>6.0f}  middle {got[len(got) // 2]:>6}  most {got[-1]:>6}")
    return lines or ["  none yet (the record keeps Paper from the publish after 2322 on)"]


def check():
    rows = [{"done": True, "paper": n, "level": lv} for n, lv in ((100, 3), (300, 3), (200, 20))] + [{"paper": 999}]
    lines = paper_lines(rows)
    assert "3 matches" in lines[0] and "average    200" in lines[0] and "middle    200" in lines[0] and "level 1-5" in lines[1], lines
    plane = lambda gun: {"body": "b", "nose": "n", "wings": "w", "tail": "t", "guns": [gun, gun], "s": 60, "dmg": {gun: 100}, "shots": {gun: 10}, "hits": {gun: 5}}
    assert ("two weapons", "x + x") in things(plane("x")) and ("booster", "no booster") in things(plane("x"))
    assert abs(expected(1000, 1000) - 0.5) < 1e-9 and expected(1400, 1000) > 0.9
    def rigged(wins, of, folders=12, better=1000):  # gun x beats gun y `wins` times in `of`, flown by `folders` people
        pilots = [{"who": f"x{i}", "rating": better, "planes": [plane("x")]} for i in range(folders)] + [{"who": f"y{i}", "rating": 1000, "planes": [plane("y")]} for i in range(folders)]
        row = lambda i, won: {"b": i % folders + 1 + (0 if won else folders), "bp": 1, "v": i % folders + 1 + (folders if won else 0), "vp": 1, "how": "weapon", "t": i}
        return [{"pilots": pilots, "folds": [row(i, i < wins) for i in range(of)]}]
    x = ("weapon", "x")
    assert duels(rigged(140, 200), False)[x].verdict() == "LOOK: too strong?" and duels(rigged(140, 200), False)[("weapon", "y")].verdict() == "LOOK: too weak?"
    assert duels(rigged(104, 200), False)[x].verdict() == "fine" and duels(rigged(40, 50), False)[x].verdict() == "too few"
    assert duels(rigged(140, 200, folders=3), False)[x].verdict() == "too few", "three people prove nothing about a gun"
    assert duels(rigged(180, 200, better=1400), False)[x].verdict() == "fine", "better pilots should win more"
    assert ("body", "b") not in duels(rigged(140, 200), False), "both sides had it"
    robot = rigged(140, 200)
    robot[0]["pilots"][0] |= {"bot": "ace"}
    assert duels(robot, False)[x].n < duels(robot, True)[x].n
    robot[0]["pilots"][0]["skill"] = 1.2
    row = levels(robot)[1]
    assert row[1] > 0 and row[0] <= row[1] and not levels(rigged(140, 200)), "only fights with a bot"
    print("check OK")


def main():
    args = sys.argv[1:]
    if "--check" in args:
        return check()
    if "--file" in args:
        data = json.loads(Path(args[args.index("--file") + 1]).read_text(encoding="utf-8-sig"))
        matches = data if isinstance(data, list) else [data]
    else:
        fetch()
        since = args[args.index("--since") + 1] if "--since" in args else ""
        matches = [json.loads(f.read_text(encoding="utf-8")) for f in sorted(OUT.glob("*.json")) if f.name >= since]
    matches = [m for m in matches if m.get("why") != "dev_end" or "--file" in args]  # (a match ended by a dev button)
    if matches:
        report(matches, "--bots" in args)


if __name__ == "__main__":
    main()
