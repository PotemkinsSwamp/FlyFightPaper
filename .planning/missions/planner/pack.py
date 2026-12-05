# Packs the Mission Planner's cut pieces for upload (Alan's go 2026-12-04), with the preview's fixes and each paper's
# soft shadow baked in (SHADOW px of room round every shadowed piece; ink drawings get none).
# Out: upload/planner-book-left.png, planner-book-right.png (the open book in two halves, native size, each under
# Roblox's 1024), planner-title.png (1024 wide), planner-pieces-1.png and -2.png (1024 sheets), and
# upload/PlannerLayout.txt (piece = picture x y w h, shadow room included where it applies).
import os
import numpy as np
from PIL import Image, ImageFilter

os.makedirs("upload", exist_ok=True)
SHADOW = 20
OFF, BLUR, STRENGTH = (5, 7), 5, 0.72
P = {n: Image.open(f"pieces/{n}.png").convert("RGBA") for n in
     ["book", "title", "rowA", "rowB", "rowC", "labelGreen", "labelCream", "swapTab", "claimPaper", "daysGrid",
      "tickBox", "tick", "circle"]}

# the preview's fixes (preview.py: same code)
def fresher_green(img):
    a = np.array(img).astype(float)
    m = a[:, :, 3] > 200
    a[:, :, :3] = np.clip(a[:, :, :3] * (np.array([178, 206, 120]) / a[m][:, :3].mean(0)), 0, 255)
    return Image.fromarray(a.round().astype(np.uint8))

def no_nub(img):
    a = np.array(img)
    dot = a[40:70, 766:798].copy()
    dark = dot[:, :, :3].mean(2) < 110
    a[0:78, 757:806] = a[0:78, 707:756]
    a[50:80, 766:798][dark] = dot[dark]
    return Image.fromarray(a)

P["labelGreen"] = fresher_green(P["labelGreen"])
P["title"] = no_nub(P["title"])

def shaded(img, pad=SHADOW):
    """The piece with its soft down-right shadow under it, in `pad` px of room on every side."""
    out = Image.new("RGBA", (img.width + 2 * pad, img.height + 2 * pad), (0, 0, 0, 0))
    m = Image.new("L", out.size, 0)
    m.paste(img.split()[3], (pad + OFF[0], pad + OFF[1]))
    m = m.filter(ImageFilter.GaussianBlur(BLUR)).point(lambda v: round(v * STRENGTH))
    sh = Image.new("RGBA", out.size, (35, 22, 12, 0))
    sh.putalpha(m)
    out.alpha_composite(sh)
    out.alpha_composite(img, (pad, pad))
    return out

layout = [f"# shadow room round the shadowed pieces: {SHADOW}"]

# the book: shadowed, split down the spiral's middle into two pictures
book = shaded(P["book"])
half = book.width // 2
for side, box in (("left", (0, 0, half, book.height)), ("right", (half, 0, book.width, book.height))):
    im = book.crop(box)
    assert im.width <= 1024 and im.height <= 1024, im.size
    im.save(f"upload/planner-book-{side}.png")
    layout.append(f"book{side.title()} planner-book-{side} 0 0 {im.width} {im.height}")
title = shaded(P["title"]).resize((1024, round(shaded(P["title"]).height * 1024 / shaded(P["title"]).width)), Image.LANCZOS)
title.save("upload/planner-title.png")
layout.append(f"title planner-title 0 0 {title.width} {title.height}")

# the small pieces on two 1024 sheets, packed in shelves
SHADED = {"rowA", "rowB", "rowC", "labelGreen", "labelCream", "swapTab", "claimPaper"}
SHEETS = {
    "planner-pieces-1": ["rowA", "rowB", "rowC", "daysGrid"],
    "planner-pieces-2": ["labelGreen", "labelCream", "swapTab", "claimPaper", "tickBox", "tick", "circle"],
}
GAP = 6
for sheet, names in SHEETS.items():
    canvas = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    x = y = shelf = 0
    for n in names:
        im = shaded(P[n]) if n in SHADED else P[n]
        if x + im.width > 1024:
            x, y, shelf = 0, y + shelf + GAP, 0
        assert y + im.height <= 1024, (sheet, n)
        canvas.alpha_composite(im, (x, y))
        layout.append(f"{n} {sheet} {x} {y} {im.width} {im.height}")
        x, shelf = x + im.width + GAP, max(shelf, im.height)
    canvas.save(f"upload/{sheet}.png")

open("upload/PlannerLayout.txt", "w").write("\n".join(layout) + "\n")
print("\n".join(layout))
