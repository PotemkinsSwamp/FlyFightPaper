"""Make the shop's developer products on Roblox (Open Cloud, the ROBLOX_API key), off sale, and read each back.

Rows come from a JSON list ({key, name, description, price, picture}); a product whose name already exists in the
universe is reused, never made twice (Roblox can't delete products). Writes key -> product id to --out as it goes.
Never prints credentials. Usage: python tools/make_products.py LIST.json --out IDS.json [--only KEY] | --list"""
from pathlib import Path
import argparse
import json
import time
import requests

ROOT = Path(__file__).resolve().parents[1]
UNIVERSE = 10771424231  # the game Alan publishes to now; it becomes the beta (docs/plan/SHOP-LIVE-PLAN.md)
BASE = f"https://apis.roblox.com/developer-products/v2/universes/{UNIVERSE}/developer-products"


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


def existing(s):
    """Every product in the universe, by name."""
    out, token = {}, None
    while True:
        params = {"pageSize": 50} | ({"pageToken": token} if token else {})
        page = check(s.get(BASE + "/creator", params=params, timeout=30), "Listing products").json()
        for p in page.get("developerProducts", []):
            out[p["name"]] = p
        token = page.get("nextPageToken")
        if not token:
            return out


def make(s, row):
    fields = {"name": row["name"], "description": row["description"], "price": str(row["price"]),
              "isForSale": "false", "isManagedPricingEnabled": "false"}
    with (ROOT / row["picture"]).open("rb") as image:
        # Roblox sees a plain file name, never ours (lessons: suspected moderation trigger 2026-10-12).
        response = s.post(BASE, data=fields, files={"imageFile": ("icon.png", image, "image/png")}, timeout=60)
    return check(response, f"Making {row['key']}").json()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("rows", nargs="?", type=Path)
    parser.add_argument("--out", type=Path)
    parser.add_argument("--only")
    parser.add_argument("--list", action="store_true", help="print the universe's products and stop")
    args = parser.parse_args()
    s = session()
    have = existing(s)
    if args.list:
        for name, p in have.items():
            print(p["productId"], name, p["priceInformation"]["defaultPriceInRobux"], "on sale" if p["isForSale"] else "off sale")
        print(len(have), "products")
        return
    rows = json.loads(args.rows.read_text())
    ids = json.loads(args.out.read_text()) if args.out.exists() else {}
    for row in rows:
        if args.only and row["key"] != args.only:
            continue
        product = have.get(row["name"]) or make(s, row)
        got = check(s.get(f"{BASE}/{product['productId']}/creator", timeout=30), f"Reading {row['key']}").json()
        price = got["priceInformation"]["defaultPriceInRobux"]
        if got["name"] != row["name"] or price != row["price"] or got["isForSale"]:
            raise SystemExit(f"{row['key']} read back wrong: {got['name']!r}, {price} R$, on sale {got['isForSale']}")
        ids[row["key"]] = got["productId"]
        args.out.write_text(json.dumps(ids, indent=1))
        print(row["key"], got["productId"], got["name"], price, "R$, picture", got["iconImageAssetId"], "(off sale)")
        time.sleep(0.4)  # Roblox allows 3 creates a second per key owner


if __name__ == "__main__":
    main()
