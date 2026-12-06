"""Pacing test (docs/plan/RELEASE-BACKLOG.md D9, Alan 2026-12-05): how fast a player earns Paper and levels, from the
game's own config files, for a sparing, an average and a keen player, and when each part and look comes within reach.

  python tools/pacing.py                      today's numbers
  python tools/pacing.py --match 0.5          match Paper x0.5 (try a change before making it)
  python tools/pacing.py --boxes 0.5          the playtime map's small Paper boxes x0.5 (its treasure kept)

Sums, not a simulation of play: one session a day, every match the config's average match (missions.json "average"),
no friends, no paid boosts. ponytail: a day-by-day sum; a per-match model if a profile ever needs streaks of good matches.
"""
import argparse, json, math, os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
def cfg(name): return json.load(open(os.path.join(ROOT, "config", name), encoding="utf-8"))

econ, missions, catalog, looks, emotes = cfg("economy.json"), cfg("missions.json"), cfg("catalog.json"), cfg("looks.json"), cfg("emotes.json")
AVG = missions["average"]
MATCH_SECONDS = econ["reference_match"]["seconds_including_intermission"]
MATCH_XP = 1190  # docs/systems/economy-and-shop.md pacing note (average match, 12 folds); missions.json has no XP figure
PAPER_PER_ROBUX = 40000 / 1999  # the biggest Paper pack (ShopScreen PRICE)

# (name, minutes a day, daily missions done (easy, medium, hard order), weekly cards done)
PROFILES = [("Sparing", 30, 1, False), ("Average", 60, 2, True), ("Keen", 120, 3, True)]


def level_xp():
    """Total XP needed for each level (EconomyRules.levelForXP)."""
    base, step, power, cap = econ["xp_next_level_base"], econ["xp_next_level_step"], econ["xp_next_level_power"], econ["level_cap"]
    need, total, out = base, 0, {1: 0}
    for level in range(2, cap + 1):
        total += need
        out[level] = total
        need = base + math.floor(step * (level - 1) ** power)
    return out


def day(profile, args):
    """Paper, XP and chests one day of this profile earns (an average over the daily gift's 28 days)."""
    name, minutes, done, weekly = profile
    seconds = minutes * 60
    matches = seconds // MATCH_SECONDS
    match_paper = AVG["paper"] * args.match
    # Playtime map: a stop every box_seconds; a session shorter than the map never reaches the treasure (it starts over
    # after away_seconds away).
    play = econ["playtime"]
    stops = int(seconds // play["box_seconds"])
    laps, rest = divmod(stops, len(play["boxes"]))
    boxes = play["boxes"] * laps + play["boxes"][:rest]
    paper = sum(b.get("paper", 0) for b in boxes if not b.get("chest")) * args.boxes
    paper += laps * play["chest"]["paper"]["paper"] * args.treasure
    paper_boost = sum(b.get("paper_seconds", 0) for b in boxes)
    xp_boost = sum(b.get("xp_seconds", 0) for b in boxes)
    # Daily gift: the 28 days averaged; boosts count as doubled match time.
    gift = econ["daily_gift"]["rewards"]
    paper += sum(g.get("paper", 0) for g in gift) / len(gift) * args.gift
    paper_boost += sum(g.get("paper_seconds", 0) for g in gift) / len(gift)
    xp_boost += sum(g.get("xp_seconds", 0) for g in gift) / len(gift)
    chests = sum(1 for g in gift if "chest" in g) / len(gift)
    # Matches, with boosts doubling the share of match time they cover, and tally marks (1% a mark, one a match).
    tally = sum(min(i, econ["tally"]["max_marks"]) * econ["tally"]["paper_per_mark"] for i in range(matches)) / max(1, matches)
    paper += matches * match_paper * (1 + tally) + match_paper * min(1, paper_boost / seconds) * matches
    xp = matches * MATCH_XP * (1 + min(1, xp_boost / seconds)) * args.xp
    # Daily missions (easiest first) and, for weekly players, the weekly cards spread over the week.
    tiers = missions["tiers"]
    for t in ["easy", "medium", "hard"][:done]:
        paper += tiers[t]["reward"]["paper"] * args.missions; xp += tiers[t]["reward"]["xp"] * args.xp
    if weekly and matches * 7 >= sum(tiers[t]["matches"] for t in ("two_day", "three_day", "five_day")):
        paper += sum(tiers[t]["reward"].get("paper", 0) for t in ("two_day", "three_day", "five_day")) / 7 * args.weekly
        chests += 3 / 7  # two Sticker chests and the Blue Ribbon target
    return {"matches": matches, "paper": paper, "xp": xp, "chests": chests}


def first_day(per_day, amount):
    return math.ceil(amount / per_day) if per_day > 0 else None


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--match", type=float, default=1.0)
    p.add_argument("--boxes", type=float, default=1.0)
    p.add_argument("--treasure", type=float, default=1.0, help="the playtime map's treasure Paper")
    p.add_argument("--gift", type=float, default=1.0, help="daily gift Paper")
    p.add_argument("--missions", type=float, default=1.0, help="daily mission Paper")
    p.add_argument("--weekly", type=float, default=1.0, help="weekly card Paper")
    p.add_argument("--xp", type=float, default=1.0, help="all XP")
    p.add_argument("--parts", type=float, default=1.0, help="part Paper prices")
    args = p.parse_args()
    xp_for = level_xp()
    parts = [dict(x, paper_price=round(x["paper_price"] * args.parts, -2)) for k in ("structures", "weapons", "utilities")
             for x in catalog[k] if x.get("paper_price", 0) > 0]
    weapons = sorted((w["min_level"], round(w["paper_price"] * args.parts, -2), w["name"]) for w in catalog["weapons"])
    tier = looks["tiers"]
    print(f"Settings: {vars(args)}. One match = {MATCH_SECONDS / 60:.1f} min.\n")
    for prof in PROFILES:
        d = day(prof, args)
        print(f"== {prof[0]}: {prof[1]} min a day, {d['matches']} matches, {prof[2]} daily mission(s)"
              f"{', weekly cards' if prof[3] else ''}")
        print(f"   {d['paper']:,.0f} Paper a day (about {d['paper'] / PAPER_PER_ROBUX:,.0f} R$ at the biggest pack), "
              f"{d['xp']:,.0f} XP, {d['chests'] * 7:.1f} chests a week")
        def level_day(level): return first_day(d["xp"], xp_for[level])
        print("   Level 12 on day", level_day(12), "| 22 on day", level_day(22), "| 40 on day", level_day(40), "| 50 on day", level_day(50))
        # Weapons: open when both the level and the running total of their Paper are reached (bought in level order).
        spent, line = 0, []
        for level, price, wname in weapons:
            if price == 0: continue
            spent += price
            line.append(f"{wname} day {max(level_day(level), first_day(d['paper'], spent))}")
        print("   Weapons, bought in order:", ", ".join(line))
        # Progress every day (Alan 2026-12-05): every part bought in level order as soon as level and Paper allow;
        # the days something new arrives (a part or a level), and the longest wait with nothing new.
        spent, got = 0, set()
        for x in sorted(parts, key=lambda x: (x["min_level"], x["paper_price"])):
            spent += x["paper_price"]
            got.add(max(level_day(x["min_level"]), first_day(d["paper"], spent)))
        levels = {level_day(l) for l in range(2, 51)}
        news = sorted(got | levels)
        gaps = [b - a for a, b in zip(news, news[1:])]
        print(f"   A new part on {len(got)} different days; the longest wait for a new part "
              f"{max(b - a for a, b in zip(sorted(got), sorted(got)[1:]))} days; for anything new (part or level) {max(gaps)} days"
              f" (from day {news[gaps.index(max(gaps))]}); days 1-28: {max(g for a, g in zip(news, gaps) if a < 28)} days")
        print(f"   Every part ({sum(x['paper_price'] for x in parts):,} Paper): day",
              max(first_day(d["paper"], sum(x["paper_price"] for x in parts)), level_day(max(x["min_level"] for x in parts))))
        print("   One skin at today's Paper: " + ", ".join(f"{t} day {first_day(d['paper'], tier[t]['paper'])}"
              for t in ("common", "rare", "legendary", "mythical")))
        print("   At the proposed prices (Robux x 20): " + ", ".join(f"{t} {p:,} day {first_day(d['paper'], p)}"
              for t, p in (("common", 1000), ("rare", 4000), ("legendary", 12000), ("mythical", 24000))))
        dear = max(t.get("paper", 0) for t in emotes["tiers"].values())
        print(f"   The dearest emote ({dear:,} Paper): day {first_day(d['paper'], dear)}\n")


if __name__ == "__main__":
    main()
