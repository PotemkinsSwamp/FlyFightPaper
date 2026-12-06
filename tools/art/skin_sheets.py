"""The Common skins' printed sheets, drawn in code (Alan picked this way over TextureCraft, 2026-11-16):
    python tools/art/skin_sheets.py [id ...]      -> assets/models/planes/skins/<id>.png (1024, no empty texels)
One picture a skin in the assets/models/planes/skin-sheet layout: TOP (x across, z along, nose up), SIDE (y across,
z along) and FRONT (x across, y up). A design is written against the plane's own studs (X right, Y up, Z back from the
nose) so stripes and rows line up between the views, drawn 3 times too big and shrunk (smooth edges), with a faint paper
grain. Look at each on real planes with skin_preview.py, and at the sheet itself before any upload (lessons.md).
Designs follow the approved concepts (.planning/skins/concepts/common-1.png, common-2.png)."""
import sys, colorsys
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]; OUT = ROOT / "assets/models/planes/skins"
N, SS = 1024, 3
K = 40.42007641175244; X0, Y0, Z0 = -8.65, -2.27, -9.506416; X1, Y1, Z1 = 8.65, 4.47, 7.9000005   # skin-sheet/layout.json
py, px = (np.mgrid[0:N * SS, 0:N * SS] + 0.5) / SS                           # sheet pixels (float), supersampled
SPLIT_X, SPLIT_Y = 24 + K * (X1 - X0), 24 + K * (Z1 - Z0)                    # the middle of the gaps between the views
TOP, SIDE = (px < SPLIT_X) & (py < SPLIT_Y), (px >= SPLIT_X) & (py < SPLIT_Y); FRONT = py >= SPLIT_Y
X = np.where(SIDE, 1.4, (px - 16) / K + X0)                                  # SIDE has no x: the body's side
Z = np.where(FRONT, Z0, (py - 16) / K + Z0)                                  # FRONT has no z: the nose
Y = np.where(SIDE, (px - 32 - K * (X1 - X0)) / K + Y0, np.where(FRONT, Y1 - (py - 32 - K * (Z1 - Z0)) / K, 1.0))
U = np.where(SIDE, (Y - Y0) * 1.3, np.abs(X))                                # "how far out from the middle": |x| seen from above, height on the side

def rgb(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)]) / 255.0
def noise(cell, seed, octaves=3):
    """Smooth blotches about `cell` sheet pixels wide, 0..1."""
    rng, out, amp, total = np.random.default_rng(seed), 0, 1.0, 0
    for o in range(octaves):
        g = max(2, int(N / cell * 2 ** o) + 2)
        a = Image.fromarray((rng.random((g, g)) * 255).astype(np.uint8)).resize((N * SS, N * SS), Image.BICUBIC)
        out, total, amp = out + amp * np.asarray(a, float) / 255, total + amp, amp / 2
    return out / total
def pick(mask, a, b): return np.where(mask[..., None], a, b)
def finish(col, name):
    grain = 1 + 0.035 * (noise(3, 99, 1) - 0.5) + 0.03 * (noise(60, 98, 2) - 0.5)   # paper: fine tooth and soft blotches
    out = (np.clip(col * grain[..., None], 0, 1)).reshape(N, SS, N, SS, 3).mean((1, 3))
    OUT.mkdir(parents=True, exist_ok=True); Image.fromarray((out * 255 + 0.5).astype(np.uint8)).save(OUT / (name + ".png")); print(name)

def carbon_fiber():
    """Dark 2/2 twill weave of 8 px strands, light one way and dark the other; a thin red pinstripe down the middle."""
    W = 8.0; i, j = np.floor(px / W), np.floor(py / W); fx, fy = px / W - i, py / W - j
    warp = ((i + j) % 4) < 2
    across, along = np.where(warp, fx, fy), np.where(warp, fy, fx)
    run = np.where(warp, (i + j) % 4 + along, (i + j) % 4 - 2 + along) / 2
    v = np.sin(np.pi * across) ** 0.6 * (0.55 + 0.45 * np.sin(np.pi * np.clip(run, 0, 1))) * (0.94 + 0.06 * np.sin(across * W * 2.4 * np.pi))
    g = np.where(warp, 0.16, 0.07) + np.where(warp, 0.34, 0.15) * v
    col = np.stack((g * 0.97, g * 0.99, g * 1.06), -1)
    d = np.where(SIDE, 99, np.abs(X)) * K                                     # px from the middle line
    return pick(d < 4, pick(d < 2.6, rgb("#F53D38"), rgb("#4D050A")), col)

def racing_stripe():
    """Racing red with two wide cream stripes down the middle that run up and over the body's ridge and the tail fin
    (Alan 2026-11-16: the ridge cut each stripe in half). The ridge's steep sides take the SIDE picture: every body's
    crest is at y 1.40 (slim 1.24) and its side walls stop at 0.95 to 1.0, so SIDE is cream from y 0.97 up, with the
    red line between the stripes on the crest (body and nose only: fins are taller). Measured from the sheet copies
    (.planning/skins/tests/faces/faces.py)."""
    red = rgb("#C9202B") * (0.94 + 0.12 * noise(140, 3, 2))[..., None]
    cream, edge = rgb("#F2E6CC"), rgb("#7A0F18")
    d = np.abs(X)                                                             # TOP and FRONT: cream out to 0.75 studs each side
    flat = pick(d < 0.07, red, pick(d < 0.75, cream, pick(d < 0.81, edge, red)))
    crest = (Y > 1.31) & (Z < 4.5)
    side = pick(crest, red, pick(Y > 0.97, cream, red))                       # no line at the ridge's foot: one unbroken stripe a side
    return pick(SIDE, side, flat)

def eight_bit(cover=0.5, colours=("#FF2FB0", "#19D3FF", "#FFE52A", "#8B3DFF", "#19D3FF", "#FF2FB0"), base="#1A1A4A"):
    """Chunky pixels: `cover` of the blocks bright (small same-colour patches), the rest the dark purple-blue base,
    spread evenly so every part shows both (Alan 2026-11-16: the first pass, 39% in clumps, was mostly purple with none
    on top of the nose; the second, 75% and no purple, was "too much ... like rainbow"; he took the third: half and
    half, in pink, cyan, yellow and violet only, no orange or green)."""
    B = 20; gi, gj = (px // B).astype(int), (py // B).astype(int); g = N // B + 2
    rng = np.random.default_rng(8)
    def field(cell):                                                         # blotchy random field per block
        lo = rng.random((g // cell + 2, g // cell + 2)); f = np.kron(lo, np.ones((cell, cell)))[:g, :g]
        return 0.45 * f + 0.55 * rng.random((g, g))
    f = field(2); on, hue = f > np.quantile(f, 1 - cover), (field(2) * 12).astype(int) % 6
    # Safety (lessons.md, the 2026-10-12 bans): no 5 x 5 window may come near a hooked cross (or its mirror), as bright
    # on dark, dark on bright or in one colour: 21 or more of its 25 blocks matching gets repaired (the cross's own
    # blocks change group), then everything is checked again.
    S = np.array([[1, 0, 1, 1, 1], [1, 0, 1, 0, 0], [1, 1, 1, 1, 1], [0, 0, 1, 0, 1], [1, 1, 1, 0, 1]], bool)
    def near(mask):
        win = np.lib.stride_tricks.sliding_window_view(mask, (5, 5))
        return [(i, j, p) for p in (S, S[:, ::-1]) for i, j in zip(*np.nonzero((win == p).sum((2, 3)) >= 21))]
    for _ in range(200):
        same = np.array([colours.index(colours[k % len(colours)]) for k in range(6)])[hue]   # blocks of one colour, whatever their index
        hits = [("on", h) for h in near(on)] + [("off", h) for h in near(~on)] + [(k, h) for k in set(same.flat) for h in near(on & (same == k))]
        if not hits: break
        for kind, (i, j, p) in hits:
            if kind == "on": on[i:i + 5, j:j + 5] |= ~p                      # fill the gaps round a bright cross
            elif kind == "off": on[i:i + 5, j:j + 5] |= p                    # light up a dark cross
            else: hue[i:i + 5, j:j + 5] = np.where(p & (rng.random((5, 5)) < 0.5), (kind + 1) % len(set(colours)), hue[i:i + 5, j:j + 5])
    assert not hits, "8-Bit: a block shape too close to a hooked cross is left"
    pal = np.array([rgb(colours[k % len(colours)]) for k in range(6)])
    cell = np.where(on[..., None], pal[hue], rgb(base) * (0.85 + 0.3 * rng.random((g, g, 1))))
    col = cell[gj, gi]
    edge = (np.minimum(px % B, B - px % B) < 0.8) | (np.minimum(py % B, B - py % B) < 0.8)   # a thin dark line between blocks
    return np.where(edge[..., None], col * 0.72, col)

def neon_grid():
    """Near-black with glowing cyan grid lines every 1.2 studs."""
    S = 1.2
    def line(c): d = np.abs((c / S + 0.5) % 1 - 0.5) * S * K; return np.clip(1.15 * np.exp(-(d / 1.6) ** 2) + 0.5 * np.exp(-d / 6.0), 0, 1)
    a, b = np.where(SIDE, Y, X), np.where(FRONT, Y, Z)
    glow = np.clip(np.maximum(line(a), line(b)) + 0.5 * line(a) * line(b), 0, 1)[..., None]
    return rgb("#070B16") * (1 - glow) + (rgb("#19F0E0") * (1 - glow ** 6 * 0.5) + glow ** 6 * 0.5) * glow

def flame_decals():
    """Deep blue with hot-rod flames licking back from the nose: red outside, orange, a yellow heart."""
    sway = U + 0.35 * np.sin(Z * 0.8 + U * 0.7)
    s = (sway / 2.4 + 0.5) % 1
    tongue = (1 - np.abs(2 * s - 1)) ** 0.75                                 # 0 between tongues, 1 at a tongue's middle
    length = 1.5 + 9.0 * tongue ** 0.9 + 3.0 * np.exp(-U / 3.0) + 0.8 * np.sin(sway * 5.3)   # short between tongues: the blue shows well forward
    def inside(k, back): return Z < Z0 + 1.5 + k * length - back
    col = np.broadcast_to(rgb("#1B2260"), px.shape + (3,)) * (0.9 + 0.2 * noise(120, 5, 2))[..., None]
    for k, back, c in ((1.0, -0.22, "#5A0A10"), (1.0, 0, "#E8361C"), (0.74, 0.5, "#F7861C"), (0.5, 1.1, "#FFD43A")):
        col = pick(inside(k, back) & ~FRONT, rgb(c), col)                    # FRONT is mostly back-facing edges (wing and booster ends): they stay blue
    # ...but the blunt nose's flat face is there too (|x| < 1.3, y -0.85 to 1.4; Alan 2026-11-16: it was a dark cap on a
    # flaming nose): a yellow heart with an orange and red rim where a nose's face can be, blue everywhere else.
    r = np.maximum(np.abs(X) / 1.35, np.abs(Y - 0.3) / 1.15)
    for lim, c in ((1.0, "#E8361C"), (0.86, "#F7861C"), (0.66, "#FFD43A")):
        col = pick(FRONT & (r < lim), rgb(c), col)
    return col

def tie_dye():
    """A rainbow spiral from the middle of the plane, soft and blotchy like dyed cloth."""
    dx, dy, dz = np.where(SIDE, 1.4, X), np.where(TOP, 0.0, (Y - 1.0) * 1.5), Z + 1.0
    r, ang = np.sqrt(dx * dx + dy * dy + dz * dz), np.arctan2(dz, np.where(SIDE, 1.4 + (Y - 1.0) * 1.5, dx))
    h = (ang / (2 * np.pi) + 0.11 * r + 0.16 * (noise(90, 11, 3) - 0.5)) % 1.0
    h = (np.floor(h * 6) + np.clip(((h * 6) % 1 - 0.5) * 2.2 + 0.5, 0, 1)) / 6 % 1.0      # six bands with soft bleeding edges
    v = 0.86 + 0.14 * noise(40, 12, 2); s = 0.78 + 0.2 * noise(70, 13, 2)
    i = (h * 6).astype(int) % 6; f = h * 6 - np.floor(h * 6); p, q, t = v * (1 - s), v * (1 - s * f), v * (1 - s * (1 - f))
    return np.stack([np.choose(i, c) for c in ((v, q, p, p, t, v), (t, v, v, q, p, p), (p, p, t, v, v, q))], -1)

def jungle_camo():
    """Four-colour jungle camouflage: fresh leaf green, deep green, bark brown, near-black blobs with hard edges."""
    a, b, c = noise(150, 21, 3), noise(110, 22, 3), noise(80, 23, 2)
    col = np.broadcast_to(rgb("#5FA83A"), px.shape + (3,))
    col = pick(a > 0.54, rgb("#2C6B32"), col); col = pick(b > 0.6, rgb("#6E4B2C"), col)
    return pick(c > 0.68, rgb("#1C2B1E"), col)

def checkered_flag():
    """Racing checks 0.9 studs across in near-black and warm cream (not white), squared to the plane's own studs so a
    row runs on from the top onto the side and the nose."""
    S = 0.9; a, b = np.where(SIDE, Y, X), np.where(FRONT, Y, Z)
    dark = ((np.floor(a / S) + np.floor(b / S)) % 2) == 0
    shade = (0.93 + 0.1 * noise(100, 31, 2))[..., None]
    return pick(dark, rgb("#1B1B1B"), rgb("#DDD7C3")) * shade

def tiger_stripes():
    """Bright orange with black tiger stripes: short, jagged, tapering stripes packed close and running across the plane,
    some growing out from the spine (the body's middle seen from above, the top seen from the side), some in from the
    outer edges (wing tips, the side's bottom), each its own length and thickness, edges ragged. A dark red-brown rim
    softens each. (The first pass's long wavy stripes split and joined like tyre tracks: reviewer, 2026-12-06.)"""
    rng = np.random.default_rng(42)
    out = np.where(SIDE, np.maximum(0, 1.45 - Y) * 1.6 + 1.0, np.abs(X))      # studs out from the spine
    edge = np.where(SIDE, np.maximum(0, Y + 2.0) * 1.6, 8.65 - np.abs(X))      # studs in from the outer edge
    along = np.where(FRONT, Z0 + (Y1 - Y) * 0.8, Z)                            # the nose's face: stripes run across it
    rag = 0.55 + 0.9 * noise(18, 46, 2)                                        # ragged edges
    base = rgb("#F96E10") * (0.92 + 0.14 * noise(120, 43, 2))[..., None]
    ink, rim = np.zeros(px.shape, bool), np.zeros(px.shape, bool)
    for start, seed_off, longest in ((out, 0.0, 5.5), (edge, 0.5, 4.4)):     # spine stripes reach further: small wings end well short of 8.65
        z = Z0 - 4.0 + seed_off
        while z < Z1 + 0.5:
            reach, w0, sl = 1.6 + (longest - 1.6) * rng.random(), 0.16 + 0.14 * rng.random(), 0.25 * (rng.random() - 0.3)
            t = start / reach
            zc = z + sl * start + 0.12 * np.sin(start * 3.1 + 6.3 * rng.random())
            hw = np.where(t < 1, w0 * (1 - np.clip(t, 0, 1)) ** 0.8 * rag, -1)
            d = np.abs(along - zc)
            ink |= d < hw; rim |= d < hw + 0.05
            z += 0.9 + 0.5 * rng.random()
    return pick(ink, rgb("#1C1C1C"), pick(rim, rgb("#8A2A0C"), base))

def spots(cell, seed):
    """One jittered spot a `cell`-stud square, in the plane's own studs (a row runs on from top to side): the distance
    to the nearest spot, its offset from it (studs) and its random 0..1 value."""
    a, b = np.where(SIDE, Y, X), np.where(FRONT, Y, Z)
    J = np.random.default_rng(seed).random((3, 64, 64))
    ia, ib = np.floor(a / cell).astype(int), np.floor(b / cell).astype(int)
    best, da_, db_, val = np.full(a.shape, 9e9), np.zeros(a.shape), np.zeros(a.shape), np.zeros(a.shape)
    for oa in (-1, 0, 1):
        for ob in (-1, 0, 1):
            ja, jb = (ia + oa) % 64, (ib + ob) % 64
            ca, cb = (ia + oa + 0.2 + 0.6 * J[0][ja, jb]) * cell, (ib + ob + 0.2 + 0.6 * J[1][ja, jb]) * cell
            d = np.hypot(a - ca, b - cb); m = d < best
            best, da_, db_, val = np.where(m, d, best), np.where(m, a - ca, da_), np.where(m, b - cb, db_), np.where(m, J[2][ja, jb], val)
    return best, da_, db_, val

def leopard_spots():
    """Warm gold with dark brown leopard rosettes (broken rings round a deeper orange middle) and a few small solid
    spots, as the concept (.planning/skins/next-round/commons-3.png)."""
    d, da, db, v = spots(0.75, 61)
    r = 0.22 + 0.1 * v
    d = d * (1 + 0.5 * (noise(22, 63, 2) - 0.5)) * (1 + 0.25 * np.cos(np.arctan2(db, da) * 2 + v * 9))   # lumpy, a little long
    ring = (d < r) & (d > r * 0.5) & (noise(10, 64, 1) > 0.25)               # mostly closed, a nick or two
    solid = (v < 0.22) & (d < r * 0.45)
    col = rgb("#E9A93A") * (0.9 + 0.16 * noise(130, 62, 2))[..., None]
    col = pick((d < r * 0.55) & (v >= 0.22), rgb("#C9781E"), col)
    return pick(ring | solid, rgb("#3B2412"), col)

def digital_camo():
    """Square pixel camouflage, blocks 0.2 studs across, in navy, steel blue, grey and pale grey-blue."""
    B = 14
    by, bx = ((py // B) * B + B / 2) * SS, ((px // B) * B + B / 2) * SS
    by, bx = np.clip(by, 0, N * SS - 1).astype(int), np.clip(bx, 0, N * SS - 1).astype(int)
    a, b, c = (noise(cell, s, 3)[by, bx] for cell, s in ((150, 71), (110, 72), (80, 73)))
    col = np.broadcast_to(rgb("#9AA7BA"), px.shape + (3,))
    col = pick(a > 0.52, rgb("#5A7698"), col); col = pick(b > 0.58, rgb("#2B3C5E"), col)
    return pick(c > 0.66, rgb("#6B7077"), col)

def plaid():
    """Red and black buffalo check 1.3 studs across: black where the black bands cross, a dark red-black weave where
    one band runs, plain red between; a fine diagonal twill on all of it."""
    S = 2.0; a, b = np.where(SIDE, Y, X), np.where(FRONT, Y, Z)
    ba, bb = (a / S) % 1 < 0.5, (b / S) % 1 < 0.5
    weave = ((px + py) % 3 < 1.5)
    col = pick(ba & bb, rgb("#141414"), pick(ba ^ bb, pick(weave, rgb("#5A0C10"), rgb("#2A0A0B")), rgb("#C21D24")))
    return col * (0.93 + 0.07 * ((px - py) % 4 < 2))[..., None]

def denim():
    """Faded blue jeans: indigo twill you can see, lighter worn streaks along the plane, double orange stitching down
    each side of the body, a stitched back pocket with two copper rivets on each wing, a lighter patch on one side.
    (The first pass ran long dashed seams down the wings: on a plane they read as runway markings.)"""
    tw = 0.86 + 0.2 * (((px - py) % 6) < 3)                                   # twill ridges
    a, b = np.where(SIDE, Y, X), np.where(FRONT, Y, Z)
    streak = noise(40, 82, 2) * 0.6 + 0.4 * (np.sin(a * 2.2 + 3 * noise(200, 83, 1)) * 0.5 + 0.5)
    fade = np.clip((streak - 0.45) * 1.8, 0, 1) * (0.5 + 0.5 * noise(160, 81, 2))
    col = (rgb("#22406E") * (1 - fade[..., None]) + rgb("#8AA6C8") * fade[..., None]) * tw[..., None]
    sew, rivet = rgb("#E3902E"), rgb("#B8733A")
    def dashed(dist, along): return (np.abs(dist) < 0.035) & ((along * K % 10) < 6)
    top = ~SIDE & ~FRONT
    stitch = top & (dashed(np.abs(X) - 0.85, Z) | dashed(np.abs(X) - 0.97, Z)) | SIDE & (dashed(Y - 0.5, Z) | dashed(Y - 0.38, Z))
    # back pocket: a five-sided shape, 2.2 studs wide, on each wing (|x| 3.2..5.4, z 0.0..2.4, pointed at the back)
    u, w = np.abs(X) - 4.3, Z - 0.0
    inside = top & (np.abs(u) < 1.1) & (w > 0) & (w < 2.4 - 0.5 * np.abs(u) / 1.1)
    ring = top & (np.abs(u) < 1.1) & (w > -0.06) & (w < 2.46 - 0.5 * np.abs(u) / 1.1) & ~(
        (np.abs(u) < 1.0) & (w > 0.08) & (w < 2.32 - 0.5 * np.abs(u) / 1.1))
    col = pick(inside, col * 0.9, col)
    stitch |= ring & (((np.abs(u) + w) * K % 9) < 5.5)
    dots = top & ((np.hypot(np.abs(u) - 1.0, w - 0.12) < 0.09))
    patch = SIDE & (Z > 1.0) & (Z < 3.2) & (Y > -0.2) & (Y < 0.9)
    col = pick(patch, rgb("#6F90BA") * tw[..., None], col)
    edge = patch & ((np.minimum(Z - 1.0, 3.2 - Z) < 0.08) | (np.minimum(Y + 0.2, 0.9 - Y) < 0.08))
    stitch |= edge & ((np.where(np.minimum(Z - 1.0, 3.2 - Z) < 0.08, Y, Z) * K % 9) < 5.5)
    return pick(dots, rivet, pick(stitch, sew, col))

def notebook_doodles():
    """Soft yellow lined notebook paper (blue rules across the plane; a red margin line ran slantwise over a wing, so it is gone) covered in blue and
    red ballpoint doodles, scattered about one a 2.4-stud square: stars, targets, round spirals, arrows, little paper planes and
    rockets, with some squares left empty (smileys and rounded stars read as flowers). No words, no zig-zags, spirals round (never square)."""
    a, b = np.where(SIDE, Y, X), np.where(FRONT, Y, Z)
    col = np.broadcast_to(rgb("#F3E3A2"), px.shape + (3,)) * (0.96 + 0.06 * noise(120, 91, 2))[..., None]
    col = pick(np.abs((b / 0.34) % 1 - 0.5) * 0.34 < 0.018, rgb("#8FB2D9"), col)
    C = 2.4; ia, ib = np.floor(a / C).astype(int), np.floor(b / C).astype(int)
    R = np.random.default_rng(92).random((5, 64, 64)); ka, kb = ia % 64, ib % 64
    ca, cb = (ia + 0.32 + 0.36 * R[0][ka, kb]) * C, (ib + 0.32 + 0.36 * R[1][ka, kb]) * C
    th = R[2][ka, kb] * 6.283; kind = (R[3][ka, kb] * 7).astype(int); red = R[4][ka, kb] < 0.3   # kind 6: an empty square
    du, dv = (a - ca) / 0.6, (b - cb) / 0.6                                   # a doodle about 1.2 studs across
    u, v = du * np.cos(th) + dv * np.sin(th), -du * np.sin(th) + dv * np.cos(th)
    r, phi = np.hypot(u, v), np.arctan2(v, u)
    def seg(x0, y0, x1, y1):
        ex, ey = x1 - x0, y1 - y0; t = np.clip(((u - x0) * ex + (v - y0) * ey) / (ex * ex + ey * ey), 0, 1)
        return np.hypot(u - x0 - t * ex, v - y0 - t * ey)
    pts = [((0.9 if k % 2 == 0 else 0.38) * np.cos(k * np.pi / 5), (0.9 if k % 2 == 0 else 0.38) * np.sin(k * np.pi / 5)) for k in range(10)]
    star = np.minimum.reduce([seg(*pts[k], *pts[(k + 1) % 10]) for k in range(10)])   # a sharp five-point star, straight edges
    target = np.minimum(np.abs(r - 0.8), np.minimum(np.abs(r - 0.45), np.where(r < 0.12, 0, 9)))
    sp = 0.16; s = (r / sp - phi / (2 * np.pi)); spiral = np.where(r < 0.85, np.abs((s % 1) - 0.5) * sp * 2 - 0.0, 9) + np.where(r < 0.85, 0, 9)
    arrow = np.minimum(seg(-0.8, 0, 0.8, 0), np.minimum(seg(0.8, 0, 0.45, 0.3), seg(0.8, 0, 0.45, -0.3)))
    plane = np.minimum.reduce([seg(0.85, 0, -0.65, 0.5), seg(0.85, 0, -0.65, -0.5), seg(-0.65, 0.5, -0.4, 0), seg(-0.65, -0.5, -0.4, 0), seg(0.85, 0, -0.4, 0)])
    rocket = np.minimum.reduce([seg(-0.75, 0.15, 0.45, 0.15), seg(-0.75, -0.15, 0.45, -0.15), seg(0.45, 0.15, 0.9, 0), seg(0.45, -0.15, 0.9, 0),
                                seg(-0.75, 0.15, -0.75, -0.15), seg(-0.45, 0.15, -0.8, 0.4), seg(-0.8, 0.4, -0.75, 0.15),
                                seg(-0.45, -0.15, -0.8, -0.4), seg(-0.8, -0.4, -0.75, -0.15), np.abs(np.hypot(u - 0.15, v) - 0.08),
                                seg(-0.75, 0.07, -0.95, 0.0), seg(-0.75, -0.07, -0.95, 0.0)])   # long body, nose, fins, porthole, a flame
    d = np.choose(kind, [star, target, spiral, arrow, plane, rocket, np.full(u.shape, 9.0)])
    ink = d < 0.085
    return pick(ink, pick(red, rgb("#C8302C"), rgb("#2A4AA8")), col)

def desert_camo():
    """Four-colour desert camouflage: sand, tan, brown and coffee blobs with hard edges (jungle_camo's way, its own
    colours and blobs)."""
    a, b, c = noise(60, 51, 2), noise(45, 52, 2), noise(34, 53, 2)                # blobs a third the jungle's size (the concept's)
    col = np.broadcast_to(rgb("#E2C68E"), px.shape + (3,))
    col = pick(a > 0.54, rgb("#C79A64"), col); col = pick(b > 0.6, rgb("#865A3A"), col)
    return pick(c > 0.68, rgb("#5E3E26"), col)

SKINS = dict(carbon_fiber=carbon_fiber, racing_stripe=racing_stripe, eight_bit=eight_bit, neon_grid=neon_grid,
             flame_decals=flame_decals, tie_dye=tie_dye, jungle_camo=jungle_camo,
             checkered_flag=checkered_flag, tiger_stripes=tiger_stripes, desert_camo=desert_camo, leopard_spots=leopard_spots,
             digital_camo=digital_camo, plaid=plaid, denim=denim, notebook_doodles=notebook_doodles)
if __name__ == "__main__":
    for name in sys.argv[1:] or SKINS: finish(SKINS[name](), name)
