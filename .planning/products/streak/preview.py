"""Streak-save picture preview: the chain framed as its products ("1 day" ... "7 days") at full size and at buy-box
size, beside approved neighbours, on the buy box's dark grey.  python -X utf8 .planning/products/streak/preview.py"""
import importlib.util, sys
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
spec = importlib.util.spec_from_file_location("pi", ROOT / "tools/art/product_icons.py")
pi = importlib.util.module_from_spec(spec); spec.loader.exec_module(pi)
chain = Image.open(Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "assets/ui/shop/ready/icon-streak-chain.png").convert("RGBA")
chain = chain.crop(chain.getchannel("A").getbbox())

def icon(days): return pi.two_x(pi.on_circle((chain, pi.inside(chain, 0.44), 0, 0)), f"{days} day" + ("s" if days > 1 else ""))

big = [icon(1), icon(7)]
small = [icon(d) for d in range(1, 8)]
neighbours = [Image.open(ROOT / f"assets/ui/products/{n}.png").convert("RGBA") for n in ("paper_boost", "emote_Nap", "chest_golden_star")]
grey = (43, 45, 49, 255)
page = Image.new("RGBA", (1180, 760), grey)
for i, im in enumerate(big):
    page.alpha_composite(im.resize((420, 420), Image.LANCZOS), (40 + i * 460, 30))
for i, im in enumerate(small + neighbours):  # 110 px: about the buy box's picture on a 1080p screen
    page.alpha_composite(im.resize((110, 110), Image.LANCZOS), (40 + i * 112, 500))
for i, im in enumerate([small[2]] + neighbours):  # phone size
    page.alpha_composite(im.resize((64, 64), Image.LANCZOS), (40 + i * 72, 640))
out = Path(__file__).parent / "streak-preview.jpg"
page.convert("RGB").save(out, quality=92)
icon(3).save(Path(__file__).parent / "icon-3days.png")
print(out)
