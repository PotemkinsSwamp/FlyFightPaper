"""The page Alan sees: his reference picture beside the built ray gun, then the gun on the UFO.
Run after make.py: python .planning/skins/ufo/gun/sheet.py  ->  review/ray-gun-for-alan.jpg"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import numpy as np

G = Path(__file__).resolve().parent
R = G / 'review'
W, PAD, BG, INK, SOFT = 1800, 36, (16, 28, 38), (255, 255, 255), (130, 226, 190)
bold = lambda n: ImageFont.truetype('segoeuib.ttf', n)
plain = lambda n: ImageFont.truetype('segoeui.ttf', n)


def fit(im, w, h=None):
    k = w / im.width if h is None else min(w / im.width, h / im.height)
    return im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)


rows = []  # each row: [(caption, picture)], pictures already sized


def row(*cells, height=None):
    w = (W - PAD * (len(cells) + 1)) // len(cells)
    h = height or min(round(im.height * w / im.width) for _, im in cells)
    out = []
    for caption, im in cells:
        k = max(w / im.width, h / im.height)   # fill the cell, trim the overflow evenly
        big = im.resize((round(im.width * k) + 1, round(im.height * k) + 1), Image.LANCZOS)
        x, y = (big.width - w) // 2, (big.height - h) // 2
        out.append((caption, big.crop((x, y, x + w, y + h))))
    rows.append(out)


ref = Image.open(G / 'ray-gun-reference.jpg').convert('RGB')
alone = Image.open(R / 'alone.png').convert('RGB').transpose(Image.FLIP_LEFT_RIGHT)  # turned to point the way his picture does
row(('Your picture (only the barrel end applies)', ref.crop((262, 62, 679, 262))),
    ('The ray gun, built (heavy size)', alone.crop((0, 20, 1250, 620))), height=400)
row(('On the UFO, heavy guns in all four sockets', Image.open(R / 'hero.png').convert('RGB')),
    ('Close up on the left wing', Image.open(R / 'close.png').convert('RGB').crop((0, 150, 1400, 750))), height=470)
row(*[(name + ' weapon', Image.open(R / ('size-%s.png' % name.lower())).convert('RGB').crop((150, 120, 750, 480)))
      for name in ('Light', 'Medium', 'Heavy')], height=340)
chase = Image.open(R / 'chase.png').convert('RGB')
row(('Game camera behind the plane: the wing hides the guns', chase.crop((90, 200, 1190, 580))),
    ('Straight from the front', fit(Image.open(R / 'front.png').convert('RGB'), 1500)), height=300)

H = 110 + sum(58 + r[0][1].height + 26 for r in rows) + 10
page = Image.new('RGB', (W, H), BG)
d = ImageDraw.Draw(page)
d.text((PAD, 30), 'UFO ray gun  /  first build', font=bold(44), fill=INK)
d.text((W - PAD, 46), 'Blender only  /  nothing uploaded', font=bold(26), fill=SOFT, anchor='ra')
y = 110
for cells in rows:
    w = (W - PAD * (len(cells) + 1)) // len(cells)
    for i, (caption, im) in enumerate(cells):
        x = PAD + i * (w + PAD)
        d.text((x, y), caption, font=bold(27), fill=INK)
        page.paste(im, (x, y + 58))
    y += 58 + cells[0][1].height + 26
page.save(R / 'ray-gun-for-alan.jpg', quality=92)

# Tone check (mine): the gun's lit steel against the UFO's silver band in the same render.
hero = np.asarray(Image.open(R / 'hero.png').convert('RGB')).astype(int)
band = hero[330:360, 620:700].reshape(-1, 3)
a = np.asarray(alone).astype(int).reshape(-1, 3)
steel = a[(abs(a[:, 0] - a[:, 1]) < 18) & (a[:, 2] - a[:, 0] < 40) & (a[:, 2] - a[:, 0] > -5) & (a.sum(1) < 720) & ~((a[:, 2] > 200) & (a[:, 0] < 160))]
print('UFO silver band median', np.median(band, 0), '| gun steel median', np.median(steel, 0), 'darkest tenth', np.percentile(steel.sum(1) / 3, 10), 'lightest tenth', np.percentile(steel.sum(1) / 3, 90))
