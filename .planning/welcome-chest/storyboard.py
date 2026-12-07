"""Preview of the welcome chest moment (3 frames) over a real game frame: python storyboard.py"""
import importlib.util
from pathlib import Path
from PIL import Image, ImageDraw, ImageEnhance

HERE = Path(__file__).parent
ROOT = HERE.parents[1]
spec = importlib.util.spec_from_file_location("cards", ROOT / ".planning/first-minutes/fold-cards/cards.py")
cards = importlib.util.module_from_spec(spec); spec.loader.exec_module(cards)

UI = ROOT / "assets/ui"
back = Image.open(HERE / "backdrop.jpg").convert("RGBA")
W, H = back.size
dim = ImageEnhance.Brightness(back).enhance(0.55)  # the game behind, dimmed like "What next?"
plane = Image.open(UI / "mainmenu/ready/plane.png").convert("RGBA").transpose(Image.FLIP_LEFT_RIGHT)  # flies left to right
sheet = Image.open(UI / "hangarshelf/chests/classroom-chests.png").convert("RGBA")
chest = sheet.crop((0, 0, sheet.width // 2, sheet.height // 2)); chest = chest.crop(chest.getchannel("A").getbbox())  # the Paper chest
banner = Image.open(HERE / "banner.png").convert("RGBA")
button = Image.open(UI / "shop/ready/claim-green.png").convert("RGBA")


def fit(im, w): return im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)


CH = fit(chest, 230)
cx, cy = W // 2, int(H * 0.53)  # where the chest rests


def frame(step):
    f = dim.copy(); d = ImageDraw.Draw(f)
    if step == 1:  # the plane comes in carrying the chest on a string
        p = fit(plane, 360).rotate(-8, expand=True, resample=Image.BICUBIC)
        px, py = int(W * 0.28), int(H * 0.06)
        f.alpha_composite(p, (px, py))
        hook = (px + p.width // 2, py + int(p.height * 0.62))
        top = (hook[0] + 10, hook[1] + 170)
        d.line([hook, top], fill=(92, 60, 34, 255), width=5)
        f.alpha_composite(CH, (top[0] - CH.width // 2, top[1] - 8))
    if step >= 2:  # dropped in the middle with a bounce; the plane leaving top right
        if step == 2:
            p = fit(plane, 260).rotate(14, expand=True, resample=Image.BICUBIC)
            f.alpha_composite(p, (int(W * 0.74), -40))
        f.alpha_composite(CH, (cx - CH.width // 2, cy - CH.height // 2))
    if step == 3:  # the crayon banner over it, and Open it!
        b = fit(banner, 820)
        bx, by = cx - b.width // 2, cy - CH.height // 2 - b.height - 24
        f.alpha_composite(b, (bx, by))
        # words inside the banner's flat middle band (its left and right fifths are the folded ends)
        cards.words(f, "Welcome, pilot!", cx, by + b.height * 0.40, 58, (255, 255, 255), box=int(b.width * 0.62))
        k = fit(button, 340)
        kx, ky = cx - k.width // 2, cy + CH.height // 2 + 14
        f.alpha_composite(k, (kx, ky))
        cards.words(f, "Open your gift!", cx, ky + k.height / 2, 42, (255, 255, 255), box=k.width - 60)
    return f


frames = [frame(i) for i in (1, 2, 3)]
strip = Image.new("RGB", (W, H * 3 + 40), (30, 30, 30))
for i, f in enumerate(frames):
    strip.paste(f.convert("RGB"), (0, i * (H + 20)))
strip.save(HERE / "storyboard.jpg", quality=90)
frames[2].convert("RGB").save(HERE / "frame-3.jpg", quality=92)
