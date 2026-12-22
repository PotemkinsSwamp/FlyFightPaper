"""Which gun wins when only the guns differ: bots of one skill, every plane the same but its guns, muted matches in the open
First Fold Studio. Needs Alan's go (it takes over Studio Play), about 9.5 minutes a match, almost no tokens:
  python tools/weapon_test.py one-gun 4                                        the game's own numbers
  python tools/weapon_test.py one-gun 4 --balance '{"weapons.pellet.damage":1.6}'   numbers on trial (shared/Balance's names)
  python tools/weapon_test.py one-gun 0 --report FILES...                       only the table, for records already saved
Records go to match-records/test/ (not in git). A fair gun wins about half its duels with the others. The +- is one standard
error: a gap under two of them proves nothing. Bots shoot as told and never snipe on purpose: a gun that rewards a good
shot over a long distance (the Paperclip) is stronger in people's hands than here."""
import base64, json, statistics, sys, time
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "match-records" / "test"
PLACE = 132768925825316
CLASSIC = {"body": "body_standard", "nose": "nose_0", "wings": "wings_0", "tail": "tail_0"}  # spots: heavy, medium, light, light; carries 6
ROLL = {"body": "body_heavy_mk2", "nose": "nose_0", "wings": "wings_0", "tail": "tail_0"}  # heavy, heavy, medium; carries 8


def plane(name, base, *guns):
    spots = 4 if base["body"].startswith("body_standard") else 3
    return {"name": name, "loadout": dict(base, weapon_mounts=list(guns) + [False] * (spots - len(guns)))}


TOUGH = {"nose": "nose_2", "wings": "wings_1", "tail": "tail_2"}  # the parts tools/balance_sim.py finds best at most levels
SETS = {
    # the six guns ruled 2026-12-22, each on a plane it is strong on (a Pellet weighs 2 now: three on a Classic Fold)
    "ruled": [plane("3 Staple", CLASSIC, *["staple"] * 3), plane("2 Rubber + 2 Spitball", CLASSIC, "rubber", "rubber", "spitball", "spitball"),
              plane("free 3 Pellet", CLASSIC, *["pellet"] * 3), plane("Clip + 2 Pellet", CLASSIC, "paperclip", "pellet", "pellet"), plane("2 Popper", CLASSIC, "popper", "popper")],
    # the simulation's strongest and weakest (2026-12-21): does the real game agree?
    "suspects": [plane("Swift 2 Pellet", dict(TOUGH, body="body_slim"), *["pellet"] * 2), plane("free 3 Pellet", CLASSIC, *["pellet"] * 3),
                 plane("Courier 2 Clip + Pellet", dict(TOUGH, body="body_standard_mk2"), "paperclip", "paperclip", "pellet"),
                 plane("Classic 2 Popper", dict(TOUGH, body="body_standard"), "popper", "popper"), plane("Toilet Roll 3 Spitball", dict(TOUGH, body="body_heavy_mk2"), *["spitball"] * 3)],
    # as many of one gun as the plane can hold
    "one-gun": [plane("3 Pellet", CLASSIC, *["pellet"] * 3), plane("3 Staple", CLASSIC, *["staple"] * 3), plane("3 Rubber", CLASSIC, *["rubber"] * 3),
                plane("2 Tack", CLASSIC, *["thumbtack"] * 2), plane("2 Clip", CLASSIC, *["paperclip"] * 2)],
    # the Paperclip at its most (3) against the rest, on the big plane
    "big": [plane("3 Clip", ROLL, *["paperclip"] * 3), plane("3 Pellet", ROLL, *["pellet"] * 3), plane("3 Tack", ROLL, *["thumbtack"] * 3),
            plane("3 Staple", ROLL, *["staple"] * 3), plane("2 Crayon", ROLL, "crayon", "crayon")],
    # whole planes, filled the way a player would
    "full": [plane("3 Pellet", CLASSIC, *["pellet"] * 3), plane("2 Clip + Pellet", CLASSIC, "paperclip", "paperclip", "pellet"),
             plane("2 Tack + Pellet", CLASSIC, "thumbtack", "thumbtack", "pellet"), plane("Popper + Pellet", CLASSIC, "pellet", "popper"),
             plane("Crayon + Pellet", CLASSIC, "crayon", False, "pellet")],
}


def guns(p):
    count = defaultdict(int)
    for g in (p["planes"][0].get("guns") or []):
        count[g] += 1
    return " + ".join(f"{n} {g}" for g, n in sorted(count.items(), key=lambda x: -x[1])) or "none"


def report(records):
    rows = defaultdict(lambda: defaultdict(float))
    dist, secs, versus = defaultdict(list), defaultdict(list), defaultdict(lambda: [0, 0])
    for m in records:
        for p in m["pilots"]:
            if not p.get("bot"):
                continue
            r = rows[guns(p)]
            r["pilots"] += 1
            r["points"] += p.get("points") or 0
            for x in p["planes"]:
                r["s"] += x.get("s") or 0
                for what in ("shots", "hits", "dmg"):
                    r[what] += sum((x.get(what) or {}).values())
        for f in m.get("folds") or []:
            lose = m["pilots"][f["v"] - 1]
            if not lose.get("bot"):
                continue
            if not f.get("b"):
                rows[guns(lose)]["alone"] += 1
                continue
            win = m["pilots"][f["b"] - 1]
            if not win.get("bot"): continue  # (a person joined in: not a test of the gun)
            a, b = guns(win), guns(lose)
            rows[a]["folds"] += 1
            rows[b]["downs"] += 1
            if f.get("dist"): dist[a].append(f["dist"])
            if f.get("secs"): secs[a].append(f["secs"])
            if a != b:
                rows[a]["won"] += 1
                rows[a]["duels"] += 1
                rows[b]["duels"] += 1
                versus[a, b][0] += 1
                versus[a, b][1] += 1
                versus[b, a][1] += 1
    print(f"\n{len(records)} matches")
    print(f"  {'guns':28}{'duels':>6}{'won':>6}{'+-':>5}{'folds':>7}{'downs':>7}{'crashes':>8}{'dmg/min':>9}{'hit':>6}{'fold at':>9}{'takes':>8}{'points':>8}")
    order = sorted(rows, key=lambda g: -rows[g]["won"] / max(rows[g]["duels"], 1))
    for g in order:
        r = rows[g]
        n = max(r["duels"], 1)
        share = r["won"] / n
        print(f"  {g:28}{r['duels']:>6.0f}{100 * share:>5.0f}%{100 * (share * (1 - share) / n) ** 0.5:>5.0f}{r['folds']:>7.0f}{r['downs']:>7.0f}{r['alone']:>8.0f}"
              f"{r['dmg'] / max(r['s'] / 60, 1e-9):>9.0f}{100 * r['hits'] / max(r['shots'], 1):>5.0f}%{statistics.median(dist[g] or [0]):>9.0f}{statistics.median(secs[g] or [0]):>7.1f}s{r['points'] / r['pilots']:>8.0f}")
    print("\n  who beats whom (share won, duels)")
    for a in order:
        print(f"  {a:28}" + "  ".join(f"{b}: {100 * versus[a, b][0] / versus[a, b][1]:.0f}% ({versus[a, b][1]})" for b in order if b != a and versus[a, b][1]))


def play(studio, builds, balance, tier, label, n):
    studio.lua("Edit", f'''workspace:SetAttribute("DevMute",true) workspace:SetAttribute("DevBotTier","{tier}")
workspace:SetAttribute("DevBotBuilds",[==[{json.dumps(builds)}]==]) workspace:SetAttribute("DevBalance",{f"[==[{balance}]==]" if balance else "nil"})
game.ReplicatedStorage.FlyFightPaper:SetAttribute("DevBots",10) return "set"''')
    print(f"match {n}:", studio.call("start_stop_play", {"is_start": True}), flush=True)
    try:
        time.sleep(6)
        studio.lua("Client", 'local r=game.ReplicatedStorage.FlyFightPaper:WaitForChild("RoundAction",30) task.wait(5) r:FireServer("mapReady") task.wait(2) r:FireServer("join") task.wait(6) return "joined"', 90)
        since, size = time.time(), ""
        while time.time() - since < 600:
            time.sleep(12)
            size = studio.lua("Server", 'local s=game.ServerStorage.MatchStatus:Invoke() local r=game.ServerStorage:GetAttribute("MatchRecord") return r and "done "..#r or tostring(s.phase).." "..tostring(game.ReplicatedStorage.FlyFightPaper:GetAttribute("Balance"))')
            if n == 1 and time.time() - since < 26: print("  ", size, flush=True)
            if size.startswith("done"): break
        if not size.startswith("done"):
            print("  no record:", size, flush=True)
            return None
        text = "".join(studio.lua("Server", f'''local t=buffer.tostring(game:GetService("EncodingService"):Base64Encode(buffer.fromstring(game.ServerStorage:GetAttribute("MatchRecord"))))
return "<"..t:sub({k + 1},{k + 12000})..">"''').split("<", 1)[1].rsplit(">", 1)[0] for k in range(0, int(size.split()[1]) * 4 // 3 + 8, 12000))
        record = json.loads(base64.b64decode(text))
        OUT.mkdir(parents=True, exist_ok=True)
        path = OUT / f"{label}-{time.strftime('%m%d-%H%M')}.json"
        path.write_text(json.dumps(record), encoding="utf-8")
        print("  saved", path.name, flush=True)
        return record
    finally:
        studio.call("start_stop_play", {"is_start": False})
        time.sleep(4)


def main():
    args = sys.argv[1:]
    if "--report" in args:
        report([json.loads(Path(f).read_text(encoding="utf-8")) for f in args[args.index("--report") + 1:]])
        return
    option = lambda name, default: args[args.index(name) + 1] if name in args else default
    name, count, balance, tier = args[0], int(args[1]), option("--balance", ""), option("--tier", "experienced")
    if balance: json.loads(balance)
    sys.argv = sys.argv[:1]  # (run_bot_matches reads its own words from it)
    import run_bot_matches as studio
    studio.SID = next(s["id"] for s in json.loads(studio.call("list_roblox_studios", {}).splitlines()[-1])["studios"] if s.get("placeId") == PLACE)
    label, records = option("--label", name + ("-trial" if balance else "")), []
    try:
        for n in range(1, count + 1):
            record = play(studio, SETS[name], balance, tier, label, n)
            if record: records.append(record)
    finally:
        print(studio.lua("Edit", 'for _,k in {"DevMute","DevBotTier","DevBotBuilds","DevBalance"} do workspace:SetAttribute(k,nil) end game.ReplicatedStorage.FlyFightPaper:SetAttribute("DevBots",nil) return "cleared"'), flush=True)
        if records: report(records)


if __name__ == "__main__":
    main()
