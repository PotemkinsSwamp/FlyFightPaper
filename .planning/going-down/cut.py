"""Cut a Codex sheet (items on a see-through background) into one PNG per item.

    python cut.py sheets/sheet-bits.png            -> pieces/sheet-bits-1.png ... and pieces/sheet-bits-contact.jpg
    python cut.py sheets/sheet-bits.png a b c ...  -> pieces/a.png, pieces/b.png ... (names in the order the contact shows)

Items are the see-through background's islands, grown 12 px so a scribble's loose strokes stay one item; order is
top-to-bottom by row, then left-to-right.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

HERE = Path(__file__).parent
src = Path(sys.argv[1])
names = sys.argv[2:]
im = Image.open(src).convert("RGBA")
alpha = np.asarray(im)[..., 3]
mask = ndimage.binary_dilation(alpha > 24, iterations=12)
labels, n = ndimage.label(mask)
boxes = [b for b in ndimage.find_objects(labels) if (b[0].stop - b[0].start) * (b[1].stop - b[1].start) > 1500]
rowh = 140
boxes.sort(key=lambda b: (b[0].start // rowh, b[1].start))
out = HERE / "pieces"
out.mkdir(exist_ok=True)
contact = Image.new("RGB", (im.width, im.height), (120, 120, 120))
contact.paste(im, (0, 0), im)
draw = ImageDraw.Draw(contact)
for i, (ys, xs) in enumerate(boxes):
    piece = im.crop((xs.start, ys.start, xs.stop, ys.stop))
    a = np.asarray(piece)[..., 3]
    ty, tx = np.nonzero(a > 8)
    piece = piece.crop((tx.min(), ty.min(), tx.max() + 1, ty.max() + 1))  # tight to its own pixels
    name = names[i] if i < len(names) else f"{src.stem}-{i + 1}"
    piece.save(out / f"{name}.png")
    draw.rectangle((xs.start, ys.start, xs.stop, ys.stop), outline=(255, 0, 0), width=3)
    draw.text((xs.start + 6, ys.start + 4), f"{i + 1} {name} {piece.width}x{piece.height}", fill=(255, 255, 0))
contact.save(out / f"{src.stem}-contact.jpg", quality=88)
print(n, "islands,", len(boxes), "items")
