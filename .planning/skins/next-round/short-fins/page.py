"""One page of the five short-fin concepts for Alan (sixth tile: the Crystal Jet with its body crystals put back): python page.py  ->  mythicals-short-fins.jpg"""
import os
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
IDS = ["ufo", "crystal-jet", "pixel-invader", "phantom", "boombox"]
W, H, GAP = 1200, 675, 12

FILES = [os.path.join(i, f"{i}.png") for i in IDS] + [os.path.join("crystal-jet", "crystal-jet-round2.png")]
pics = [Image.open(os.path.join(HERE, f)).convert("RGB").resize((W, H), Image.LANCZOS) for f in FILES]
page = Image.new("RGB", (2 * W + 3 * GAP, 3 * H + 4 * GAP), (240, 240, 240))
for n, p in enumerate(pics):
    page.paste(p, (GAP + (n % 2) * (W + GAP), GAP + (n // 2) * (H + GAP)))
page.save(os.path.join(HERE, "mythicals-short-fins.jpg"), quality=90)
print("page saved", page.size)
