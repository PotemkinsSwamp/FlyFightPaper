"""Make the shop's developer products and 2 passes on Roblox (Open Cloud, the ROBLOX_API key), off sale, and read
each back ([shop live plan](docs/plan/SHOP-LIVE-PLAN.md)).

Names, prices and pictures come from the game's own settings (config/*.json, the shop's price table); a name already on
Roblox is reused, never made twice (Roblox can't delete products or passes). Writes key -> id to the ids file as it goes.
Never prints credentials. Usage:
  python tools/make_products.py --dry LIST.json   write the list for review, touch nothing
  python tools/make_products.py [--only KEY]      make what's missing, off sale
  python tools/make_products.py --list            print what's on Roblox
  python tools/make_products.py --picture KEY     send a redrawn picture to every product whose key starts with KEY
  python tools/make_products.py --check           read every made product back: name, price, picture, sale (changes nothing)
  python tools/make_products.py --sync [--live]   send today's names, descriptions and prices to every made product;
                                                  --live also puts them on sale (Alan's go only: "live")"""
from pathlib import Path
import argparse
import json
import math
import re
import time
import requests

ROOT = Path(__file__).resolve().parents[1]
UNIVERSE = 10771424231  # the game Alan publishes to now; it becomes the beta (docs/plan/SHOP-LIVE-PLAN.md)
API = "https://apis.roblox.com"
KINDS = {"developer_product": (f"/developer-products/v2/universes/{UNIVERSE}/developer-products", "developerProducts", "productId", "iconImageAssetId"),
         "pass": (f"/game-passes/v1/universes/{UNIVERSE}/game-passes", "gamePasses", "gamePassId", "iconAssetId")}
IDS = ROOT / ".planning/products/roblox-ids.json"
PICTURES = "assets/ui/products/"


def config(name): return json.loads((ROOT / "config" / name).read_text(encoding="utf-8"))


def shop_prices():
    """The shop's approved price table (src/client/ShopScreen.luau PRICE): packs, boosts, passes, jar."""
    text = (ROOT / "src/client/ShopScreen.luau").read_text(encoding="utf-8")
    table = re.search(r"local PRICE = \{(.*?)\n\}", text, re.S).group(1)
    return {k: int(v) for k, v in re.findall(r"(\w+) = (\d+)", table)}


# ponytail: copies CommerceRules.partRobux; a Studio check compares every part and level before the run.
PART_ROBUX = [(700, 49), (1600, 79), (2500, 129), (4000, 199), (6000, 279), (8500, 449), (13000, 599)]


def part_robux(paper, away):
    base = next((r for limit, r in PART_ROBUX if paper <= limit), 799)
    if away == 0: return base
    return math.ceil((base + min(base, base * away / 10) + 1) / 10) * 10 - 1


def duration(minutes): return f"{minutes} minutes" if minutes < 60 else "1 hour" if minutes == 60 else f"{minutes // 60} hours"


def rows():
    """Every product and pass: key, kind, name, description, price, picture. Skips (part + levels away) aren't in
    commerce.json yet; their keys are part_<id>_skip_<n>."""
    looks, emotes, catalog, economy = config("looks.json"), config("emotes.json"), config("catalog.json"), config("economy.json")
    price = shop_prices()
    look = {x["id"]: (x, "skin") for x in looks["skins"]} | {x["id"]: (x, "trail") for x in looks["trails"]}
    emote = {e["id"]: e for e in emotes["emotes"]}
    chest = {"chest_" + c["id"]: c for c in looks["chests"]}
    parts = {}
    def walk(o):
        if isinstance(o, dict):
            if "id" in o and "name" in o and "paper_price" in o: parts[o["id"]] = o
            for v in o.values(): walk(v)
        elif isinstance(o, list):
            for v in o: walk(v)
    walk(catalog)
    out = []
    def add(key, name, description, robux, picture, kind="developer_product"):
        out.append({"key": key, "kind": kind, "name": name, "description": description, "price": robux, "picture": PICTURES + picture + ".png"})
    for p in config("commerce.json")["products"]:
        key, benefit = p["key"], p["benefit"]
        if benefit == "look_unlock":
            item, family = look[p["look_id"]]
            tier = item.get("price_tier") or ("trail" if family == "trail" else item["tier"])
            add(key, f"{item['name']} {family.title()}", f"The {item['name']} {family} for your plane." if family == "skin" else f"The {item['name']} trail behind your plane.", looks["tiers"][tier]["robux"], key)
        elif benefit == "look_deal":  # one for each kind and rarity, used again every week (docs/systems/economy-and-shop.md)
            _, family, tier = key.split("_")
            add(key, f"Weekly deal: {tier.title()} {family.title()}", f"This week's price for the {tier} {family} you picked in the shop.", p["approved_robux_price"], "weekly_deal")
        elif benefit == "part_unlock":
            part = parts[p["catalog_id"]]
            add(key, part["name"], f"Unlock the {part['name']} for your plane.", part_robux(part["paper_price"], 0), key)
            levels = part["min_level"] - 1
            for away in range(1, min(levels, 10) + 1):
                more = "+" if away == 10 and levels > 10 else ""
                add(f"{key}_skip_{away}", f"{part['name']} + skip {away}{more} level{'s' if away > 1 else ''}",
                    f"Unlock the {part['name']} now, {away}{more} level{'s' if away > 1 else ''} before you reach it.", part_robux(part["paper_price"], away), key)
        elif benefit == "emote_unlock":
            e = emote[p["emote_id"]]
            add(key, f"{e['name']} Emote", f"The {e['name']} emote.", emotes["tiers"][e["tier"]]["robux"], key)
        elif benefit == "chest_stock":
            c = chest[key]
            family = c["family"].title()
            add(key, f"{c['name']} ({family})", f"Opens a {c['name']} with a random {c['family']} inside.", c["robux"], key)
        elif benefit == "paper_balance":
            add(key, f"{p['amount']:,} Paper", f"{p['amount']:,} Paper to spend in the shop. Your first one is doubled.", price[key], key)
        elif benefit in ("xp_seconds", "paper_seconds"):
            what, minutes = ("XP" if benefit == "xp_seconds" else "Paper"), p["amount"] // 60
            add(key, f"2x {what}, {duration(minutes)}", f"Earn twice the {what} for {duration(minutes)} of play.", price[key], key.rsplit("_", 1)[0])
        elif benefit in ("permanent_xp", "permanent_paper"):
            what = "XP" if benefit == "permanent_xp" else "Paper"
            add(key, f"2x {what} Forever", f"Earn twice the {what}, forever.", price[key], key, "pass")
        elif benefit == "starter_pack":
            s = economy["starter_pack"]
            add(key, "Starter Pack", f"{s['tokens']} upgrade token, {s['paper']:,} Paper, {duration(s['xp_seconds'] // 60)} of 2x XP and a Paper Treasure Chest.", 99, key)
        elif benefit == "upgrade_token":
            add(key, "Upgrade Token", "Takes one part of your plane to its next condition, at any level. Upgrades start over when you prestige.", p["approved_robux_price"], key)
        elif benefit == "mode_pick":
            add(key, "Choose the Next Mode", "You choose which mode your room plays next. If you leave before it starts, the pick stays yours.", p["approved_robux_price"], key)
        elif benefit == "unfold":
            add(key, "Unfold", "Takes back every upgrade: all the Paper and tokens you used on your parts return.", p["approved_robux_price"], key)
        elif benefit == "paper_jar":
            add(key, "Paper Jar", "Break the Paper jar and keep the Paper saved inside.", price[key], key)
        elif benefit == "match_double":
            step = p["amount"]
            add(key, f"Double This Match ({[10,15,25,35,49,69,99,149,199,249,299].index(step) + 1})", "Doubles the Paper you earned this match.", step, "match_double")
        elif benefit == "streak_save":
            days, s = p["amount"], "s" * (p["amount"] > 1)
            add(key, f"Save Streak: {days} Day{s}", f"Saves {days} missed day{s} of your daily gift streak.",
                days * economy["daily_gift"]["save_robux_per_day"], key)
        elif benefit == "gift":
            add(key, "", "", 0, "")  # filled in below from its item
    by_key = {r["key"]: r for r in out}
    for r in out:
        if r["key"].startswith("gift_"):  # gifts: same price and picture as the item
            item = by_key[r["key"][5:]]
            r.update(name="Gift: " + item["name"], description="A gift for a friend: " + item["description"].split(". ")[0].rstrip(".") + ".",
                     price=item["price"], picture=item["picture"])
    return out


def session():
    settings = {}
    for line in (ROOT / ".env").read_text().splitlines():
        key, separator, value = line.partition("=")
        if separator:
            settings[key.strip()] = value.strip().strip('"').strip("'")
    s = requests.Session()
    s.headers["x-api-key"] = settings["ROBLOX_API"]
    return s


def check(response, what):
    if not response.ok:
        raise SystemExit(f"{what} failed with HTTP {response.status_code}: {response.text[:300]}")
    return response


def existing(s, kind):
    """Every product (or pass) in the universe, by name."""
    path, field, _, _ = KINDS[kind]
    out, token = {}, None
    while True:
        params = {"pageSize": 50} | ({"pageToken": token} if token else {})
        page = check(s.get(API + path + "/creator", params=params, timeout=30), "Listing").json()
        for p in page.get(field) or []:
            out[p["name"]] = p
        token = page.get("nextPageToken")
        if not token:
            return out


def make(s, row):
    path, _, idfield, _ = KINDS[row["kind"]]
    fields = {"name": row["name"], "description": row["description"], "price": str(row["price"]),
              "isForSale": "false", "isManagedPricingEnabled": "false"}
    with (ROOT / row["picture"]).open("rb") as image:
        # Roblox sees a plain file name, never ours (lessons: suspected moderation trigger 2026-10-12).
        response = s.post(API + path, data=fields, files={"imageFile": ("icon.png", image, "image/png")}, timeout=60)
    return check(response, f"Making {row['key']}").json()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--dry", type=Path, help="write the list here and stop")
    parser.add_argument("--only")
    parser.add_argument("--list", action="store_true", help="print what's on Roblox and stop")
    parser.add_argument("--check", action="store_true", help="compare every made product with today's list, change nothing")
    parser.add_argument("--sync", action="store_true", help="send today's name, description and price to every made product")
    parser.add_argument("--live", action="store_true", help="with --sync: put every product on sale (Alan's go only)")
    parser.add_argument("--picture", help="send today's picture again to every made product whose key starts with this, change nothing else")
    args = parser.parse_args()
    if args.check or args.sync:  # the shop going live (docs/plan/SHOP-LIVE-PLAN.md)
        s, ids, wrong = session(), json.loads(IDS.read_text()), 0
        for row in rows():
            if args.only and not row["key"].startswith(args.only): continue  # here --only is a key prefix
            if row["key"] not in ids:
                print(row["key"], "NOT MADE"); wrong += 1; continue
            path, _, _, iconfield = KINDS[row["kind"]]
            url = f"{API}{path}/{ids[row['key']]}"
            if args.sync:
                fields = {"name": row["name"], "description": row["description"], "price": str(row["price"]),
                          "isForSale": "true" if args.live else "false"}
                # (multipart, as Roblox's update wants: a plain form answers 415)
                check(s.patch(url, files={k: (None, v) for k, v in fields.items()}, timeout=30), f"Updating {row['key']}"); time.sleep(0.4)
            for wait in (0, 5, 15, 30, 60):  # Roblox answers 429 when read too fast
                time.sleep(wait or 0.3)
                response = s.get(url + "/creator", timeout=30)
                if response.status_code != 429: break
            got = check(response, f"Reading {row['key']}").json()
            price = got["priceInformation"]["defaultPriceInRobux"]
            problems = [f"name {got['name']!r} (list: {row['name']!r})"] if got["name"] != row["name"] else []
            problems += [f"price {price} (list: {row['price']})"] if price != row["price"] else []
            problems += [] if got[iconfield] else ["no picture"]
            problems += [] if got["isForSale"] == (args.sync and args.live) else ["on sale" if got["isForSale"] else "off sale"]
            if problems:
                wrong += 1; print(row["key"], ids[row["key"]], "; ".join(problems))
        print(f"{len(rows())} on the list, {wrong} differ")
        return
    if args.picture:  # a redrawn item (the rebuilt boosters, 2026-12-07): its part, skips and gifts all wear it
        s, ids = session(), json.loads(IDS.read_text())
        for row in rows():
            if row["key"].startswith(args.picture) and row["key"] in ids and row["kind"] == "developer_product":
                path = KINDS[row["kind"]][0]
                with (ROOT / row["picture"]).open("rb") as image:
                    check(s.patch(f"{API}{path}/{ids[row['key']]}", files={"imageFile": ("icon.png", image, "image/png")}, timeout=60), f"Picture for {row['key']}")
                print(row["key"], ids[row["key"]], "picture sent", row["picture"]); time.sleep(0.4)
        return
    if args.dry:
        args.dry.write_text(json.dumps(rows(), indent=1, ensure_ascii=False), encoding="utf-8")
        return
    s = session()
    have = {kind: existing(s, kind) for kind in KINDS}
    if args.list:
        for kind, found in have.items():
            for name, p in found.items():
                print(kind, p[KINDS[kind][2]], name, p["priceInformation"]["defaultPriceInRobux"], "on sale" if p["isForSale"] else "off sale")
        return
    ids = json.loads(IDS.read_text()) if IDS.exists() else {}
    todo = [r for r in rows() if not args.only or r["key"] == args.only]
    waiting = [r["key"] for r in todo if not (ROOT / r["picture"]).exists()]
    if waiting:
        print("No picture yet, not made:", ", ".join(waiting))
        todo = [r for r in todo if r["key"] not in waiting]
    names = [r["name"] for r in todo]
    assert len(set(names)) == len(names), "two products share a name"
    for row in todo:
        path, _, idfield, iconfield = KINDS[row["kind"]]
        made = row["name"] not in have[row["kind"]]
        thing = make(s, row) if made else have[row["kind"]][row["name"]]
        got = check(s.get(f"{API}{path}/{thing[idfield]}/creator", timeout=30), f"Reading {row['key']}").json()
        price = got["priceInformation"]["defaultPriceInRobux"]
        if got["name"] != row["name"] or price != row["price"] or got["isForSale"] or not got[iconfield]:
            raise SystemExit(f"{row['key']} read back wrong: {got['name']!r}, {price} R$, on sale {got['isForSale']}, picture {got[iconfield]}")
        ids[row["key"]] = got[idfield]
        IDS.write_text(json.dumps(ids, indent=1))
        print(row["key"], got[idfield], row["name"], price, "R$", "made" if made else "already there")
        if made: time.sleep(0.4)  # Roblox allows 3 creates a second per key owner


if __name__ == "__main__":
    main()
