"""Bumblebee: Alan's antenna sketch beside the same close-up of a finished round, and the round's page with that strip on top.
    python .planning/skins/bumblebee/build/antenna_note.py ROUND      (after whole.sh; writes ROUND/antenna-beside-sketch.jpg and
                                                                       ROUND/bumblebee-for-alan.jpg again, the strip first)
"""
import os, sys
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__)); rd = sys.argv[1]
F = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 30); INK, PAPER = (32, 30, 36), (244, 240, 230)
H = 560
# his sketch is drawn on a screenshot of the "Passing by" picture at 0.395 of its size: the same window of both
sketch = Image.open(os.path.join(HERE, "alan-antenna-sketch.png")).convert("RGB").crop((90, 80, 230, 190))
new = Image.open(os.path.join(rd, "player-passing.png")).convert("RGB").crop((221, 168, 575, 446))
front = Image.open(os.path.join(rd, "player-front-side.png")).convert("RGB").crop((330, 200, 684, 478))
pics = [im.resize((int(im.width * H / im.height), H), Image.LANCZOS) for im in (sketch, new, front)]
names = ["Your sketch on the old antenna", "The new antenna, same view", "The new pair, from the front and side"]
W = sum(p.width for p in pics) + 40
strip = Image.new("RGB", (W, H + 60), PAPER); d = ImageDraw.Draw(strip); x = 10
for p, n in zip(pics, names):
    d.text((x, 8), n, font=F, fill=INK); strip.paste(p, (x, 50)); x += p.width + 10
strip.save(os.path.join(rd, "antenna-beside-sketch.jpg"), quality=92)
page = Image.open(os.path.join(rd, "bumblebee-for-alan.jpg"))
if page.height < 2600:                                         # not yet carrying the strip
    s = strip.resize((page.width, int(strip.height * page.width / strip.width)), Image.LANCZOS)
    out = Image.new("RGB", (page.width, page.height + s.height + 10), PAPER); out.paste(s, (0, 0)); out.paste(page, (0, s.height + 10))
    out.save(os.path.join(rd, "bumblebee-for-alan.jpg"), quality=90); print(os.path.join(rd, "bumblebee-for-alan.jpg"), out.size)
