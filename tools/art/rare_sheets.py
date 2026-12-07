"""The Rare skins' pictures, drawn in code like the Commons (skin_sheets.py):
    python tools/art/rare_sheets.py [id ...]      -> assets/models/planes/skins/<id>.png and <id>-<layer>.png
A Rare is a still sheet (<id>.png, what a far-away plane wears) plus moving layers: see-through pictures that the game
slides, turns and places over the sheet (config/skin-motion.json; skins plan, "Moving Rares"). <...>-glow.png marks what
glows (white = full); with none, a glowing layer glows by its own red. A sliding layer repeats inside its own picture
(a Decal's picture smears past its edge, lessons.md), a placed one keeps a see-through border. Colour is kept under
see-through pixels so edges get no dark fringe. Watch them move on real planes with skin_motion.py before any upload."""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage, special
sys.path.insert(0, str(Path(__file__).resolve().parent)); import skin_sheets as S
from skin_sheets import N, SS, K, px, py, rgb, noise, OUT, page
ROOT_CFG = Path(__file__).resolve().parents[2] / "config" / "skin-motion.json"
import colorsys

def step(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def mix(a, b, t): return a + (b - a) * t[..., None]
def ramp(t, stops):
    xs = [p for p, _ in stops]; cs = np.array([rgb(h) for _, h in stops])
    return np.stack([np.interp(t, xs, cs[:, i]) for i in range(3)], -1)
def save(name, col, alpha=None):
    """col: h x w x 3 or h x w, 0..1; a picture drawn SS times too big (the sheet's own grid) is shrunk first."""
    def fit(a): return a.reshape(N, SS, N, SS, -1).mean((1, 3)).squeeze() if a.shape[0] == N * SS else a
    col = np.clip(fit(np.asarray(col, np.float32)), 0, 1)
    if alpha is not None: col = np.dstack((col, np.clip(fit(np.asarray(alpha, np.float32)), 0, 1)))
    OUT.mkdir(parents=True, exist_ok=True); im = Image.fromarray((col * 255 + 0.5).astype(np.uint8))
    for tries in range(5):                                                                  # the virus scanner can hold a just-written file for a moment
        try: im.save(OUT / (name + ".png")); break
        except OSError:
            if tries == 4: raise
            __import__("time").sleep(1)
    print(name, col.shape)
def square(col, alpha):
    """Pad a see-through picture to a square (the game can only turn a picture whose patch on the plane is square)."""
    h, w = alpha.shape; n = max(h, w); c = np.zeros((n, n, 3), np.float32); c[:] = col.reshape(-1, 3).mean(0); a = np.zeros((n, n), np.float32)
    y, x = (n - h) // 2, (n - w) // 2; c[y:y + h, x:x + w] = col; a[y:y + h, x:x + w] = alpha; return c, a
def tnoise(h, w, size, seed, stretch=(1.0, 1.0), octaves=3):
    """Smooth noise that repeats at the picture's edges, spread evenly over 0..1 (a threshold is a share of the area).
    Blobs about `size` px wide; stretch = (down, across) makes them longer that way."""
    rng, out = np.random.default_rng(seed), 0
    fy, fx = np.fft.fftfreq(h)[:, None], np.fft.rfftfreq(w)[None, :]
    for o in range(octaves):
        s = size / 2 ** o
        n = np.fft.irfft2(np.fft.rfft2(rng.standard_normal((h, w))) * np.exp(-((fy * s * stretch[0]) ** 2 + (fx * s * stretch[1]) ** 2) * 4), s=(h, w))
        out = out + n / n.std() / 2 ** o
    return 0.5 + 0.5 * special.erf(out / out.std() / np.sqrt(2))
def voronoi(x, y, cell, seed):
    """Cracked-mud cells about `cell` px wide: (distance to the nearest seed, to the next nearest, the cell's number)."""
    g = int(N / cell) + 4; pts = np.random.default_rng(seed).random((g, g, 2)) * 0.8 + 0.1
    gx, gy = (x / cell).astype(np.float32), (y / cell).astype(np.float32); ix, iy = np.floor(gx).astype(int), np.floor(gy).astype(int)
    d1 = np.full(gx.shape, 9e9, np.float32); d2 = d1.copy(); cid = np.zeros(gx.shape, np.int32)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            cx, cy = (ix + dx + 1) % g, (iy + dy + 1) % g; p = pts[cy, cx]
            d = np.hypot(gx - (ix + dx + p[..., 0]), gy - (iy + dy + p[..., 1])).astype(np.float32)
            near = d < d1; d2 = np.where(near, d1, np.minimum(d2, d)); cid = np.where(near, cy * g + cx, cid); d1 = np.where(near, d, d1)
    return d1, d2, cid
def dots(h, w, n, seed, sigma, squash=1.0):
    """n soft dots (peak 1) scattered on a h x w picture that repeats at its edges; squash < 1 flattens them (for a
    layer the game stretches back)."""
    rng = np.random.default_rng(seed); a = np.zeros((h, w), np.float32)
    a[rng.integers(0, h, n), rng.integers(0, w, n)] = 1
    return np.clip(ndimage.gaussian_filter(a, (sigma * squash, sigma), mode="wrap") * 2 * np.pi * sigma * sigma * squash, 0, 1)

def lava():
    """Black cracked rock over molten orange (concept rare-1). The rock is a top layer with see-through cracks; the
    molten layer flows under it."""
    wx, wy = px + 34 * (noise(80, 31, 2) - 0.5), py + 34 * (noise(80, 32, 2) - 0.5)       # the cracks wander
    d1, d2, cid = voronoi(wx, wy, 92, 33); e = d2 - d1                                     # 0 on a crack's middle line
    width = 0.035 + 0.11 * noise(170, 34, 2) ** 1.5                                        # hairline to wide
    crack = 1 - step(width * 0.55, width, e)
    heat = np.exp(-np.maximum(e - width, 0) / 0.10)                                        # the rock's edge, warmed
    plate = ((cid.astype(np.int64) * 2654435761) % 1000 / 1000.0).astype(np.float32)
    rock = rgb("#2E2725") * (0.7 + 0.6 * plate)[..., None] * (0.8 + 0.4 * noise(10, 35, 2))[..., None] * (0.85 + 0.3 * noise(60, 36, 2))[..., None]
    rock = mix(rock, rgb("#0C0908"), 0.6 * step(0.5, 1.0, heat)); rock = mix(rock, rgb("#A3220A"), 0.5 * heat ** 2)
    still = ramp(np.clip((0.7 * noise(64, 53, 2) + 0.3 * noise(22, 54, 2) - 0.5) * 2.4 + 0.5, 0, 1),
                 [(0, "#B8240A"), (0.35, "#F2560C"), (0.65, "#FF9A1A"), (0.85, "#FFD23A"), (1, "#FFF3B0")])
    save("lava", mix(rock, still, crack)); save("lava-glow", np.clip(crack + 0.25 * heat ** 2, 0, 1)); save("lava-rock", rock, 1 - crack)
    m = 0.6 * tnoise(256, N, 46, 51, (0.7, 1.5)) + 0.4 * tnoise(256, N, 18, 52)           # one 256 px repeat; blobs lie across the flow so the eye sees them travel
    flow = ramp(np.clip((m - 0.5) * 1.7 + 0.5, 0, 1), [(0, "#8E1606"), (0.3, "#D93A08"), (0.55, "#FF7A12"), (0.8, "#FFC830"), (1, "#FFF6C0")])
    save("lava-flow", np.tile(flow, (4, 1, 1)))

def planet(size, r, bands, seed, ring=None, tilt=0.35):
    """A shaded planet r px across its middle on a size x size see-through picture: banded, lit from the upper left,
    with an optional ring (inner, outer as multiples of r, colour)."""
    y, x = (np.mgrid[0:size, 0:size] + 0.5 - size / 2) / r; rho2 = x * x + y * y; rng = np.random.default_rng(seed)
    nz = np.sqrt(np.clip(1 - rho2, 0, 1)); lat = y + 0.12 * np.sin(x * 5 + rng.random() * 6) * nz + 0.5 * (tnoise(size, size, r * 0.6, seed, (0.5, 3.0)) - 0.5) * 0.35
    col = ramp(np.clip(lat * 0.5 + 0.5, 0, 1), [(i / (len(bands) - 1), h) for i, h in enumerate(bands)])
    light = np.clip(-0.55 * x - 0.6 * y + 0.58 * nz, 0, 1); col = col * (0.32 + 0.85 * light)[..., None] + 0.25 * (light[..., None] ** 8)
    a = step(1.0, 1.0 - 2.5 / r, np.sqrt(rho2))
    if ring:
        ry = y / tilt; rr = np.sqrt(x * x + ry * ry); ra = step(ring[0], ring[0] + 0.08, rr) * (1 - step(ring[1] - 0.08, ring[1], rr)) * (0.55 + 0.45 * np.sin(rr * 26) ** 2)
        ra = np.where((y < 0) & (rho2 < 1), 0, ra)                                         # the far half passes behind the planet
        col = mix(col, np.broadcast_to(rgb(ring[2]), col.shape) * (0.75 + 0.25 * light)[..., None], ra * np.where(a > 0, 1, 1)); a = np.maximum(a * (1 - ra) + ra, ra * 0.92)
    return np.clip(col, 0, 1), a
def orbit(size, bodies):
    """A little solar system on a see-through picture the game turns about its middle: (distance from the middle as a
    share of half the picture, angle, planet(...) arguments; bands "sun" = a glowing sun). Returns colour, how solid, glow."""
    col, alpha, glow = np.zeros((size, size, 3), np.float32), np.zeros((size, size), np.float32), np.zeros((size, size), np.float32); col[:] = rgb("#30205A")
    for dist, ang, r, bands, seed, ring in bodies:
        box = int(r * (3.6 if bands == "sun" else 2 * (ring[1] if ring else 1)) + 8) // 2 * 2
        if bands == "sun":
            y, x = (np.mgrid[0:box, 0:box] + 0.5 - box / 2) / r; rr = np.hypot(x, y)
            c = ramp(np.clip(rr, 0, 1), [(0, "#FFFFF0"), (0.55, "#FFE680"), (1, "#FF9A1A")]); a = np.clip(step(1.0, 0.9, rr) + 0.6 * np.exp(-(np.clip(rr - 0.9, 0, 9) / 0.3) ** 2), 0, 1) * step(1.8, 1.5, rr); g = a
        else: c, a = planet(box, r, bands, seed, ring); g = 0.3 * a
        cx, cy = int(size / 2 + dist * size / 2 * np.cos(ang) - box / 2), int(size / 2 + dist * size / 2 * np.sin(ang) - box / 2)
        sl = (slice(cy, cy + box), slice(cx, cx + box)); col[sl] = mix(col[sl], c, a); alpha[sl] = np.maximum(alpha[sl], a); glow[sl] = np.maximum(glow[sl], g)
    return col, alpha, glow

def galaxy():
    """Deep space with purple and blue clouds (concept rare-1) and still stars; drifting stars, two rings of orbiting
    planets and a comet are layers (Alan 2026-11-16: "Everything should move, like planets orbit ... comets ... stars
    twinkle")."""
    a, b, c = noise(300, 41, 4), noise(190, 42, 4), noise(120, 43, 3)
    col = np.broadcast_to(rgb("#0B0A2C"), px.shape + (3,))
    col = mix(col, rgb("#2A1F8C"), step(0.40, 0.62, a)); col = mix(col, rgb("#7B2BD0"), 0.85 * step(0.50, 0.70, b))
    col = mix(col, rgb("#2B7BEA"), 0.6 * step(0.55, 0.72, c) * step(0.35, 0.6, a)); col = mix(col, rgb("#E55AD0"), 0.8 * step(0.66, 0.80, b) * step(0.45, 0.6, c))
    small, big = dots(N, N, 520, 44, 0.9), dots(N, N, 60, 45, 1.7); still = np.clip(small * 0.9 + big, 0, 1)
    stars = np.kron(still, np.ones((SS, SS), np.float32)); save("galaxy", mix(col, rgb("#F4F6FF"), stars)); save("galaxy-glow", still)
    # Drifting stars: one 512 px repeat, flattened by half because the game shows half the picture over the whole sheet.
    s1, s2, s3 = dots(512, N, 150, 46, 1.3, 0.5), dots(512, N, 46, 47, 2.3, 0.5), dots(512, N, 18, 48, 3.2, 0.5)
    rng = np.random.default_rng(49); spark = np.zeros((512, N), np.float32); spark[rng.integers(0, 512, 16), rng.integers(0, N, 16)] = 1
    cross = np.clip(ndimage.gaussian_filter(spark, (0.5, 11), mode="wrap") * 28 + ndimage.gaussian_filter(spark, (5.5, 1.0), mode="wrap") * 28, 0, 1)
    al = np.clip(s1 + s2 + s3 + cross, 0, 1); tint = (np.clip(s2, 0, 1)[..., None] * rgb("#9CC8FF") + np.clip(s3, 0, 1)[..., None] * rgb("#FFC8F0") + (1 - np.clip(s2 + s3, 0, 1))[..., None] * rgb("#FFFFFF"))
    save("galaxy-stars", np.tile(tint, (2, 1, 1)), np.tile(al, (2, 1)))
    jup, ice, teal, red = ("#F6D8A8", "#E08A3C", "#F2C48A", "#B85A2A", "#F0D2A0", "#D0763A"), ("#DFF8FF", "#7FD8F2", "#3FA8E0", "#BFF0FF"), ("#B8FFF0", "#2FD6C0", "#12908C", "#7FF0DC", "#1AA89C"), ("#FFB090", "#E8482C", "#A8241C", "#F0703C")
    pink = ("#FFD0F0", "#E06AD0", "#9A3AB0", "#F09AE0")
    # One small system a wing, so no planet is cut by the body's step: a sun with two planets, a giant with two moons.
    for name, bodies in (("a", [(0, 0, 54, "sun", 60, None), (0.45, 0.3, 33, ice, 62, None), (0.72, 3.6, 37, teal, 63, (1.3, 1.8, "#FFE08A"))]),
                         ("b", [(0, 0, 78, jup, 61, None), (0.52, 2.0, 23, red, 64, None), (0.79, 5.2, 30, pink, 66, None)])):
        c, a, g = orbit(512, bodies); save("galaxy-planets-" + name, c, a); save("galaxy-planets-" + name + "-glow", g)
    h, w = 800, 240; y, x = np.mgrid[0:h, 0:w] + 0.5; x = (x - w / 2) / (w / 2); t = (y - 70) / (h - 90)   # head near the top, tail down
    head = np.exp(-(x * x * (w / 2) ** 2 + (y - 70) ** 2) / (2 * 19.0 ** 2)); halo = np.exp(-(x * x * (w / 2) ** 2 + (y - 70) ** 2) / (2 * 40.0 ** 2))
    tail = np.where(t > 0, np.exp(-(x / (0.16 + 0.5 * np.clip(t, 0, 1))) ** 2 * 2.2) * (1 - np.clip(t, 0, 1)) ** 1.6, 0) * (0.75 + 0.25 * tnoise(h, w, 30, 65, (6, 0.6)))
    al = np.clip(head * 1.5 + halo * 0.6 + tail * 1.25, 0, 1) * step(1.0, 0.86, np.abs(x)) * step(h, h - 30, y) * step(0, 16, y)
    save("galaxy-comet", *square(ramp(np.clip(head * 1.6 + tail * 0.35 + halo * 0.3, 0, 1), [(0, "#4A7BFF"), (0.35, "#7FD8FF"), (0.7, "#DFF6FF"), (1, "#FFFFFF")]), al))

def squash(a):
    """A picture that repeats top to bottom, flattened to half its height and stacked twice: the game shows half of it
    over the whole sheet and slides it by the other half."""
    a = np.asarray(a, np.float32); b = a.reshape(a.shape[0] // 2, 2, *a.shape[1:]).mean(1); return np.concatenate((b, b))

def slime():
    """Bright toxic goo on dark paper (concept rare-1): two layers of thick goo slide to the tail at different speeds,
    the quick one over the slow one, so lobes push out, merge and split and the outline never holds still (Alan
    2026-11-16: one sliding goo picture "doesn't really look like slime oozing"; pools with thin drips under them hid
    the drips)."""
    def layer(seed, size, cover):                                                          # one repeat: colour, how solid, glow
        g = 0.6 * tnoise(N, N, size, seed, (2.4, 0.8)) + 0.4 * tnoise(N, N, size * 0.45, seed + 1, (1.8, 0.9))
        lo = np.quantile(g, 1 - cover); h = step(lo, lo + 0.2, g); body = step(0.12, 0.30, h)
        gy, gx = np.gradient(ndimage.gaussian_filter(h, 2.0, mode="wrap")); shine = np.clip((-gx - gy) * 26, 0, 1) ** 1.5
        bub = dots(N, N, 70, seed + 2, 3.2) * step(0.5, 0.8, h)
        col = mix(ramp(h, [(0, "#16600A"), (0.35, "#43B410"), (0.75, "#86EE22"), (1, "#B4FF45")]), rgb("#F1FFC2"), np.clip(shine * 0.85 + bub * 0.9, 0, 1))
        return col, body, np.clip(bub + 0.5 * shine + 0.15, 0, 1) * body
    (c1, b1, g1), (c2, b2, g2) = layer(71, 130, 0.42), layer(81, 92, 0.36)
    paper = rgb("#252C24") * (0.8 + 0.4 * tnoise(N, N, 40, 74))[..., None]
    save("slime", mix(mix(paper, c1, b1), c2, b2)); save("slime-glow", np.maximum(g1 * (1 - b2), g2))
    save("slime-slow", squash(c1), squash(b1)); save("slime-slow-glow", squash(g1)); save("slime-fast", squash(c2), squash(b2)); save("slime-fast-glow", squash(g2))

def holographic():
    """Crinkled silver foil with pastel facets (concept rare-2); rainbow bands and a glint line slide over it."""
    d1, d2, cid = voronoi(px + 22 * (noise(60, 81, 2) - 0.5), py + 22 * (noise(60, 82, 2) - 0.5), 54, 83)
    k = cid.astype(np.int64) * 2654435761; facet = (k % 1000 / 1000.0).astype(np.float32); edge = np.exp(-(d2 - d1) / 0.05)
    pal = np.array([rgb(h) for h in ("#C9B8F0", "#B4E2F2", "#F2C2E0", "#C4F0D6", "#D6D8E8")])[(k // 1000) % 5]
    still = np.stack([np.interp((px * 0.9 + py) / 300 % 1, [0, 0.25, 0.5, 0.75, 1], c) for c in np.array([rgb(h) for h in ("#FF9AD8", "#9AD8FF", "#B8FFC8", "#FFF0A0", "#FF9AD8")]).T], -1)
    col = mix(rgb("#B4BACC") * 0.45 + pal * 0.55, still, np.full(px.shape, 0.35)) * (0.62 + 0.26 * facet + 0.12 * edge)[..., None]
    save("holographic", col)
    y, x = np.mgrid[0:256, 0:N] + 0.5; t = tnoise(256, N, 90, 85)
    hue = (y / 256 + 1.6 * x / N + 0.5 * (t - 0.5)) % 1                                    # slanted bands, one 256 px repeat
    band = np.stack([np.interp(hue, [0, 0.2, 0.4, 0.6, 0.8, 1], c) for c in np.array([rgb(h) for h in ("#FF4AC8", "#7A5CFF", "#32C8FF", "#4CF0A0", "#FFE04A", "#FF4AC8")]).T], -1)
    save("holographic-rainbow", np.tile(band, (4, 1, 1)), np.tile(0.55 + 0.3 * tnoise(256, N, 60, 86), (4, 1)))
    y, x = np.mgrid[0:N, 0:N] + 0.5; d = y - (N * 0.5 + 0.10 * (x - N / 2))               # one slanted bright line in the middle of the picture
    save("holographic-glint", np.ones((N, N, 3), np.float32), np.clip(np.exp(-(d / 3.5) ** 2) + 0.3 * np.exp(-(d / 10.0) ** 2), 0, 1) * 0.9)

def glitch():
    """Dark navy with broken bars of red, cyan and violet (concept rare-2). Bars are flat and never touch the bar above
    or below (no shape can build up: lessons.md, hooked-cross scan). The layer that snaps in holds colour ghosts, torn
    slabs and bright lines."""
    rng = np.random.default_rng(91); kind = np.zeros((N, N), np.int8); y = 0
    while y < N - 30:
        y += int(rng.integers(5, 26)); bar = int(rng.integers(6, 24)); x = int(rng.integers(0, 60))
        while x < N:
            ln = int(rng.integers(18, 240)); kind[y:y + bar, x:x + ln] = rng.choice([1, 1, 2, 2, 3]); x += ln + int(rng.integers(20, 200))
        y += bar
    pal = np.array([rgb("#15123A"), rgb("#FF2A6D"), rgb("#19E6FF"), rgb("#8A4DFF")]); col = pal[kind]
    col = np.where((kind == 0)[..., None], col * (0.8 + 0.4 * tnoise(N, N, 200, 92))[..., None], col); col[3::4] *= 0.84   # faint screen lines
    on = kind > 0; save("glitch", col); save("glitch-glow", on.astype(np.float32))
    lay = np.zeros((N, N, 4), np.float32); lay[..., :3] = rgb("#15123A")
    for dx, c in ((12, "#19E6FF"), (-12, "#FF2A6D")):
        ghost = np.roll(on, dx, 1) & ~on; lay[ghost, :3] = rgb(c); lay[ghost, 3] = 0.85
    for _ in range(5):                                                                     # torn slabs: the picture slid sideways
        y0, tall, dx = int(rng.integers(40, N - 90)), int(rng.integers(18, 56)), int(rng.choice([-1, 1]) * rng.integers(28, 80))
        lay[y0:y0 + tall, :, :3] = np.roll(col[y0:y0 + tall], dx, 1); lay[y0:y0 + tall, :, 3] = 1
    for _ in range(7):
        y0, x0 = int(rng.integers(20, N - 20)), int(rng.integers(0, N - 300)); lay[y0:y0 + 2, x0:x0 + int(rng.integers(150, 600))] = (1, 1, 1, 0.9)
    lay[:4, :, 3] = lay[-4:, :, 3] = 0; lay[:, :4, 3] = lay[:, -4:, 3] = 0                  # a see-through rim: the shifted layer smears nothing
    save("glitch-snap", lay[..., :3], lay[..., 3])

def bolt(seed, w=420, h=840, Q=2):
    """A forked lightning bolt, top to bottom of a see-through picture: white core, blue-violet glow."""
    from PIL import ImageDraw
    rng = np.random.default_rng(seed); im = Image.new("L", (w * Q, h * Q), 0); d = ImageDraw.Draw(im)
    def run(x, y, lean, steps, width):
        pts = [(x, y)]
        for _ in range(steps):
            x = float(np.clip(x + (lean + rng.uniform(-42, 42)) * Q, 40 * Q, (w - 40) * Q)); y += rng.uniform(30, 58) * Q
            if y > (h - 40) * Q: break
            pts.append((x, y))
        d.line(pts, fill=255, width=int(width * Q), joint="curve"); return pts
    main = run(w * Q / 2, 30 * Q, 0, 40, 5)
    for i in rng.choice(np.arange(2, len(main) - 3), 4, replace=False): run(*main[i], rng.choice([-1, 1]) * rng.uniform(30, 55), int(rng.integers(3, 7)), 3)
    c = np.asarray(im, np.float32) / 255; mid, far = np.clip(ndimage.gaussian_filter(c, 3 * Q) * 2.4, 0, 1), np.clip(ndimage.gaussian_filter(c, 11 * Q) * 7, 0, 1)
    al, v = np.clip(c + 0.85 * mid + 0.55 * far, 0, 1), np.clip(c + 0.7 * mid + 0.25 * far, 0, 1)
    yy, xx = np.mgrid[0:h * Q, 0:w * Q]; al *= step(0, 24 * Q, np.minimum(np.minimum(xx, w * Q - xx), np.minimum(yy, h * Q - yy)))
    small = lambda a: a.reshape(h, Q, w, Q, -1).mean((1, 3)).squeeze()
    return small(ramp(v, [(0, "#5A6CFF"), (0.5, "#B8C8FF"), (1, "#FFFFFF")])), small(al)

def thunderstorm():
    """Dark blue-violet storm clouds (concept rare-2); lighter wisps roll back over them and a bolt flashes on the wings,
    lighting the clouds' pale edges."""
    a, b = noise(230, 101, 4), noise(95, 102, 3); c = np.clip((0.6 * a + 0.4 * (1 - np.abs(b - 0.5) * 2) - 0.5) * 2.6 + 0.2, 0, 1)   # billows
    save("thunderstorm", ramp(c, [(0, "#10142E"), (0.4, "#232A5C"), (0.65, "#3B3F8E"), (0.85, "#6A63C0"), (1, "#A9A6E8")])); save("thunderstorm-glow", step(0.5, 0.95, c))
    t = tnoise(N, N, 150, 103, (1.0, 1.7)); save("thunderstorm-clouds", squash(ramp(t, [(0, "#5A60A8"), (1, "#B8BCF2")])), squash(0.6 * step(0.52, 0.86, t)))
    save("thunderstorm-bolt", *square(*bolt(104)))

def circuit_board():
    """Dark green board with gold and cyan lines (concept rare-2). The lines are see-through cuts in the board layer; a
    solid layer under it carries the light that runs along them. Lines only run straight down the plane or at 45
    degrees, in bundles (no square corners, no crossings: lessons.md, hooked-cross scan)."""
    from PIL import ImageDraw
    Q, rng = 2, np.random.default_rng(111); im = Image.new("L", (N * Q, N * Q), 0); d = ImageDraw.Draw(im); holes = []
    def pad(x, y, r=12): d.ellipse([(x - r) * Q, (y - r) * Q, (x + r) * Q, (y + r) * Q], fill=255); holes.append((x, y))
    for x0 in np.arange(30, N, 112) + rng.integers(-20, 20, len(np.arange(30, N, 112))):
        mid, y = [(float(x0), -10.0)], -10.0; x = float(x0)
        while y < N + 10:                                                                  # the bundle's middle line: runs and 45-degree jogs
            y += float(rng.integers(70, 260)); mid.append((x, y)); k = float(rng.choice([-1, 1]) * rng.integers(1, 4) * 19); x += k; y += abs(k); mid.append((x, y))
        for i in range(int(rng.integers(2, 5))):
            a, b = (0, len(mid)) if rng.random() < 0.45 else sorted(rng.choice(np.arange(0, len(mid), 2), 2, replace=False) + np.array([0, 2]))
            pts = [(px_ + i * 19, py_) for px_, py_ in mid[a:b]]
            if len(pts) < 2: continue
            d.line([(u * Q, v * Q) for u, v in pts], fill=255, width=8 * Q, joint="curve")
            if a > 0: pad(*pts[0])
            if b < len(mid): pad(*pts[-1])
    for _ in range(40): pad(float(rng.integers(20, N - 20)), float(rng.integers(20, N - 20)), 9)
    line = np.asarray(im.resize((N, N), Image.BOX), np.float32) / 255; yy, xx = np.mgrid[0:N, 0:N] + 0.5
    for x, y in holes: line = np.where((xx - x) ** 2 + (yy - y) ** 2 < 4.6 ** 2, 0, line)   # the pad's drilled middle is board again
    board = mix(rgb("#0F4A33") * (0.85 + 0.3 * tnoise(N, N, 50, 112))[..., None], rgb("#23795A"), np.clip(ndimage.maximum_filter(line, 7) - line, 0, 1) * 0.8)
    alpha, led = 1 - line, np.zeros((N, N), np.float32)
    for _ in range(5):                                                                     # chips: dark blocks with silver feet down both sides
        x, y, w, h = int(rng.integers(60, N - 140)), int(rng.integers(60, N - 180)), int(rng.integers(44, 70)), int(rng.integers(70, 120))
        board[y:y + h, x - 7:x + w + 7][4::12] = rgb("#C8CCD0"); board[y:y + h, x - 7:x + w + 7][5::12] = rgb("#C8CCD0"); alpha[y:y + h, x - 7:x + w + 7][4::12] = 1; alpha[y:y + h, x - 7:x + w + 7][5::12] = 1
        board[y:y + h, x:x + w] = rgb("#16181C") * (0.9 + 0.2 * rng.random()); alpha[y:y + h, x:x + w] = 1
    for _ in range(18):                                                                    # small lights
        x, y = rng.integers(30, N - 30, 2); spot = (xx - x) ** 2 + (yy - y) ** 2 < 5.5 ** 2
        board[spot] = rgb(rng.choice(["#FF4A3A", "#4AFF6A", "#FFC83A"])); alpha[spot] = 1; led[spot] = 1
    ph = np.repeat(rng.random(N // 28 + 1), 28)[:N]                                        # every line its own timing
    glow = np.exp(-((ph[None, :] - (np.arange(N)[:, None] + 0.5) / N) % 1.0) / 0.10)       # bright head running to the tail, fading behind it
    cyan = (tnoise(8, N, 260, 113)[0] > 0.62)[None, :, None]
    pulse = mix(np.where(cyan, rgb("#1C98A0"), rgb("#B08A22")) + np.zeros((N, N, 3)), np.where(cyan, rgb("#9FFBFF"), rgb("#FFE680")) + np.zeros((N, N, 3)), glow)
    save("circuit_board", mix(pulse, board, alpha)); save("circuit_board-glow", np.clip((0.25 + 0.75 * glow) * (1 - alpha) + led, 0, 1))
    save("circuit_board-board", board, alpha); save("circuit_board-board-glow", led)
    save("circuit_board-pulse", squash(pulse)); save("circuit_board-pulse-glow", squash(0.25 + 0.75 * glow))

def word(name, text, burst, fill, seed, w=640, h=440, Q=2):
    """A comic sound word on a spiky burst, black outlines, see-through round it (Alan 2026-11-16: onomatopoeias that slam)."""
    import math
    from PIL import ImageDraw, ImageFont
    rng = np.random.default_rng(seed); im = Image.new("RGBA", (w * Q, h * Q), (0, 0, 0, 0)); n = 15
    pts = [(w * Q / 2 + (0.47 if i % 2 == 0 else 0.31 + 0.05 * rng.random()) * w * Q * math.cos(math.pi * i / n), h * Q / 2 + (0.47 if i % 2 == 0 else 0.31 + 0.05 * rng.random()) * h * Q * math.sin(math.pi * i / n)) for i in range(2 * n)]
    ImageDraw.Draw(im).polygon(pts, fill=burst, outline=(0, 0, 0, 255), width=9 * Q)
    t = Image.new("RGBA", (w * Q, h * Q), (0, 0, 0, 0))
    ImageDraw.Draw(t).text((w * Q / 2, h * Q / 2), text, font=ImageFont.truetype("impact.ttf", 150 * Q), fill=fill, anchor="mm", stroke_width=9 * Q, stroke_fill=(0, 0, 0, 255))
    t = t.transform(t.size, Image.AFFINE, (1, 0.2, -0.2 * h * Q / 2, 0, 1, 0), Image.BICUBIC).rotate(7, Image.BICUBIC)   # leaning forward and up
    im.alpha_composite(t); sq = Image.new("RGBA", (w, w), (0, 0, 0, 0)); sq.paste(im.resize((w, h), Image.LANCZOS), (0, (w - h) // 2)); sq.save(OUT / (name + ".png")); print(name)

def comic_book():
    """Red, yellow and blue fields of printed dots split by jagged black lines (concept rare-3); speed lines and three
    slamming sound words are layers."""
    X, Z = S.X, S.Z; zig = 1.3 * (np.abs(((X * 0.55 - Z * 0.22) % 2.0) - 1.0) - 0.5)       # a sawtooth edge
    f = (Z * 0.55 + X * 0.38 + zig) / 5.2; band = np.floor(f).astype(int) % 3; edge = np.abs(f - np.round(f)) * 5.2 < 0.2
    gx, gy = (px + py) / 17.0, (px - py) / 17.0; r = np.hypot(gx % 1 - 0.5, gy % 1 - 0.5)
    dot = r < 0.2 + 0.24 * noise(260, 121, 2)                                              # dots swell and shrink across the sheet
    flat = np.array([rgb("#E5261F"), rgb("#FFD21A"), rgb("#1E6FE6")])[band]; ink = np.array([rgb("#A8120E"), rgb("#FF9A1A"), rgb("#7FC0FF")])[band]
    save("comic_book", np.where(edge[..., None], rgb("#0B0B0E"), np.where(dot[..., None], ink, flat)))
    from PIL import ImageDraw
    Q, rng = 4, np.random.default_rng(122); im = Image.new("LA", (N * Q, 256 * Q), (255, 0)); d = ImageDraw.Draw(im)
    for _ in range(26):                                                                    # thin streaks, sharp end to the tail; one 256 px repeat
        x, y, ln, wd, ink_ = rng.integers(10, N - 10), rng.integers(0, 256), rng.integers(80, 215), rng.uniform(2.0, 4.5), (255 if rng.random() < 0.7 else 0)
        for wrap in (-256, 0, 256): d.polygon([((x - wd / 2) * Q, (y + wrap) * Q), ((x + wd / 2) * Q, (y + wrap) * Q), (x * Q, (y + wrap + ln) * Q)], fill=(ink_, 235))
    a = np.asarray(im.resize((N, 256), Image.BOX), np.float32) / 255
    save("comic_book-lines", np.tile(np.repeat(a[..., :1], 3, 2), (4, 1, 1)), np.tile(a[..., 1], (4, 1)))
    word("comic_book-pow", "POW!", "#FFE11A", "#E5261F", 123); word("comic_book-slam", "SLAM!", "#FFF4D0", "#1E6FE6", 124); word("comic_book-zap", "ZAP!", "#E5261F", "#FFE11A", 125)

def seg_dist(x, z, a, b, c, d):
    """Distance from (x, z) to the segment (a, b)-(c, d), and how far along it the nearest point is (same units)."""
    ex, ez = c - a, d - b; t = np.clip(((x - a) * ex + (z - b) * ez) / (ex * ex + ez * ez), 0, 1)
    return np.hypot(x - a - t * ex, z - b - t * ez), t * np.hypot(ex, ez)
MAP_PATH = [(-0.8, -6.2), (2.2, -2.6), (1.6, 0.8), (4.6, 2.6)]                             # studs from above, nose first; ends at the X
MAP_ROSE = (-4.0, 2.4)                                                                     # the compass rose's middle (its needle is a layer)
def shrink(im, w, h):
    """A PIL RGBA drawing shrunk without dark edges: premultiplied shrink, then each see-through pixel takes the colour
    of the paint nearest it (the game's layers sample between pixels). Returns colour, how solid (0..1)."""
    a = np.asarray(im.convert("RGBa").resize((w, h), Image.LANCZOS).convert("RGBA"), np.float32) / 255
    al = a[..., 3]; pre = a[..., :3] * al[..., None]; wsum = ndimage.gaussian_filter(al, 6, mode="wrap") + 1e-6
    bled = np.stack([ndimage.gaussian_filter(pre[..., i], 6, mode="wrap") for i in range(3)], -1) / wsum[..., None]
    return np.where((al > 0.5)[..., None], a[..., :3], np.clip(bled, 0, 1)), al
def sprite(n): y, x = (np.mgrid[0:n, 0:n] + 0.5 - n / 2) / (n / 2); return x, y           # -1..1 across a square picture, y down

def cut(name, join=24, least=2000, rows=None):
    """The items Codex painted alone on a see-through sheet (assets/models/planes/skins/source/<name>.png), each cut by
    its own see-through edge: spray specks within `join` px of an item stay with it. Top row first, left to right
    (`rows`: that many rows, split at the widest gaps between the items' middles, so letters with tails stay in their
    row). Returns RGBA float pictures (0..1); with `rows`, also each one's middle on the sheet (x, y px)."""
    im = np.asarray(Image.open(OUT / "source" / (name + ".png")).convert("RGBA"), np.float32) / 255; al = im[..., 3]
    groups, count = ndimage.label(ndimage.binary_dilation(al > 0.04, iterations=join))
    found = [(b, i) for i, b in enumerate(ndimage.find_objects(groups), 1) if (al[b] > 0.04).sum() >= least]
    def own(b, i):                                                                          # only its own pixels: a slanted neighbour can reach into its box
        q = im[b].copy(); q[..., 3] *= groups[b] == i; return q
    mid = lambda b: ((b[1].start + b[1].stop) / 2, (b[0].start + b[0].stop) / 2)
    if not rows:
        found.sort(key=lambda f: (round(mid(f[0])[1] / 250), mid(f[0])[0]))
        return [own(*f) for f in found]
    found.sort(key=lambda f: mid(f[0])[1]); ys = [mid(f[0])[1] for f in found]
    cuts = sorted(sorted(range(1, len(ys)), key=lambda i: ys[i - 1] - ys[i])[:rows - 1])
    out = []
    for a, b in zip([0] + cuts, cuts + [len(found)]): out += sorted(found[a:b], key=lambda f: mid(f[0])[0])
    return [own(*f) for f in out], [mid(f[0]) for f in out]
def stamp(col, piece, cx, cz, size, mask=None):
    """A painted piece laid flat on the TOP view: its middle at plane studs (cx, cz), its longer side `size` studs, upright
    = towards the nose. Returns the new colour and the piece's own see-through-ness on the sheet (0..1)."""
    h, w = piece.shape[:2]; n = max(h, w); s = size / n; piece = np.dstack((piece[..., :3] * piece[..., 3:], piece[..., 3]))  # premultiplied: no dark edge
    v, u =(S.Z - cz) / s + h / 2 - 0.5, (S.X - cx) / s + w / 2 - 0.5
    inside = S.TOP & (u > -1) & (v > -1) & (u < w) & (v < h) & (True if mask is None else mask)
    got = np.stack([ndimage.map_coordinates(piece[..., c], [v[inside], u[inside]], order=1, mode="constant") for c in range(4)], -1)
    a = np.zeros(S.X.shape, np.float32); a[inside] = got[:, 3]
    over = np.zeros(S.X.shape + (3,), np.float32); over[inside] = got[:, :3] / np.maximum(got[:, 3:], 1e-4) * (got[:, 3:] > 0)
    return mix(col, over, a), a
def alone(piece, n, room=0.9):
    """A cut piece centred on its own square see-through picture `n` px wide, filling `room` of it (for a layer the game
    turns or places); colour is spread into the see-through pixels so edges get no dark fringe."""
    h, w = piece.shape[:2]; k = room * n / max(h, w)
    im = Image.fromarray((piece * 255 + 0.5).astype(np.uint8), "RGBA").resize((max(1, round(w * k)), max(1, round(h * k))), Image.LANCZOS)
    canvas = Image.new("RGBA", (n, n), (0, 0, 0, 0)); canvas.paste(im, ((n - im.width) // 2, (n - im.height) // 2)); return shrink(canvas, n, n)

def scatter(pieces, n, count, lo, hi, seed, turn=True):
    """A see-through picture n px square that repeats top to bottom: `count` painted pieces dropped at random, each
    `lo`..`hi` px on its longer side and turned at random (turn=False: upright, for drips); a piece crossing the bottom
    carries on at the top."""
    rng = np.random.default_rng(seed); im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    for _ in range(count):
        p = pieces[rng.integers(len(pieces))]; h, w = p.shape[:2]; k = rng.uniform(lo, hi) / max(h, w)
        one = Image.fromarray((p * 255 + 0.5).astype(np.uint8), "RGBA").resize((max(1, round(w * k)), max(1, round(h * k))), Image.LANCZOS)
        if turn: one = one.rotate(rng.uniform(0, 360), expand=True, resample=Image.BICUBIC)
        x, y = rng.integers(0, n), rng.integers(0, n)
        for wrap in (-n, 0, n): im.alpha_composite(one, (int(x - one.width / 2), int(y + wrap - one.height / 2)))
    return shrink(im, n, n)
def lum(c): return c[..., :3] @ np.array([0.3, 0.59, 0.11], np.float32)

def treasure_map():
    """A busy hand-drawn pirate map painted by Codex (2026-12-06 redo; Alan on the code-drawn first try: "isn't busy
    enough ... it totally looks like you used SVG"); its compass rose, needle, red X and spark painted alone on a
    see-through sheet. Code only places them and inks the dotted route (it must run where the spark runs). Layers: the
    needle turns; the spark runs the route leg by leg; the X pulses red (the sheet's glow)."""
    col = page("treasure_map-surface"); X, Z, top = S.X, S.Z, S.TOP
    sea = step(-0.27, -0.18, col[..., 2] - col[..., 0])                                     # the painted sea is sage: it read as camouflage on the plane
    col = mix(col, np.clip(col * np.array([0.8, 0.98, 1.33], np.float32), 0, 1), sea)
    p = cut("treasure_map-pieces")
    needle = max(p, key=lambda q: q.shape[0] / q.shape[1]); rest = [q for q in p if q is not needle]
    spark = min(rest, key=lambda q: (q[..., 3] > 0.5).sum()); rest = [q for q in rest if q is not spark]
    xmark = max(rest, key=lambda q: float((q[..., 0] - q[..., 2])[q[..., 3] > 0.5].mean())); rose = next(q for q in rest if q is not xmark)
    run, dash = 0.0, np.zeros(X.shape, np.float32); wob = 0.06 * (noise(60, 205, 2) - 0.5)   # a hand's wobble along the line
    legs = list(zip(MAP_PATH, MAP_PATH[1:]))
    for i, ((a, b), (c, d)) in enumerate(legs):
        dist, s = seg_dist(X + wob, Z + wob, a, b, c, d); length = np.hypot(c - a, d - b)
        on = (((run + s) / 0.42) % 1 < 0.55) & ((s < length - 0.75) if i == len(legs) - 1 else True)   # stops short of the X
        dash = np.maximum(dash, top * on * step(0.18, 0.12, dist)); run += length
    ink = rgb("#6A1A10") * (0.75 + 0.45 * noise(10, 206, 2))[..., None]
    col = mix(col, ink, dash * (0.7 + 0.3 * noise(25, 207, 2)))
    col, _ = stamp(col, rose, *MAP_ROSE, 2.9)
    col, x_on = stamp(col, xmark, *MAP_PATH[-1], 1.45)
    halo = ndimage.gaussian_filter(x_on, 45) * 4                                             # a soft red halo round the X, so its pulse reads
    save("treasure_map", col); save("treasure_map-glow", np.clip(np.maximum(x_on * 1.2, halo), 0, 1))
    save("treasure_map-needle", *alone(needle, 512, 0.92))
    save("treasure_map-spark", *alone(spark, 256, 0.95))

CHROME = [(0, "#030406"), (0.25, "#15191F"), (0.45, "#3C4550"), (0.495, "#6A7684"), (0.5, "#FFFFFF"), (0.53, "#E4EAF0"), (0.7, "#9AA5B2"), (0.85, "#5D6774"), (1, "#B7C0CB")]   # dark floor, a sharp bright horizon, soft light above
OIL = [(0, "#3A6CFF"), (0.5, "#A04AE0"), (1, "#E8B84A")]
def liquid(phase, warp):
    """Mirror metal: sharp bright and black reflection bands (no sky: Alan, "we're inside buildings"), with an oil-slick
    tint only in a thin fringe just under each bright band's edge, so it never reads as Holographic's rainbow bands."""
    b = 0.5 + 0.5 * np.sin(2 * np.pi * (phase + warp))
    return mix(ramp(b, CHROME), ramp((phase * 2.3 + warp) % 1, OIL), 0.55 * np.exp(-((b - 0.49) / 0.03) ** 2)), b
def chrome():
    """Dark mirror chrome, the first one (Alan 2026-12-06, after two painted tries: "the first rendition of Chrome that we
    had was better than both of the last two retries"; real metal cannot mirror here, lessons.md). Layers: the reflection bands flow back like liquid metal; a faster layer of highlights slides
    and sways over them so the bands seem to warp; sharp sparkles pop on the folds now and then."""
    save("chrome", liquid(0.06 * S.Z + 0.04 * S.X, 1.3 * (noise(320, 211, 3) - 0.5))[0])     # broad areas, not stripes (the first try read as zebra)
    y, x = np.mgrid[0:N, 0:N] + 0.5
    for name, seed, bands, part in (("flow", 212, 1, False), ("shine", 213, 2, True)):
        c, b = liquid(bands * y / N + 0.2 * x / N, 1.4 * (tnoise(N, N, 260, seed, (1.3, 0.9)) - 0.5))   # repeats top to bottom
        save("chrome-" + name, squash(c), squash(step(0.48, 0.5, b) * (1 - step(0.62, 0.75, b)) * 0.9 if part else np.ones((N, N), np.float32)))
    x, y = sprite(256)
    star = np.exp(-np.abs(x) / 0.045) * np.exp(-np.abs(y) / 0.7) + np.exp(-np.abs(y) / 0.045) * np.exp(-np.abs(x) / 0.7) + np.exp(-(x * x + y * y) / 0.02)
    save("chrome-sparkle", np.ones((256, 256, 3), np.float32), np.clip(star, 0, 1) * step(1.0, 0.85, np.maximum(np.abs(x), np.abs(y))))

def cherry_blossom():
    """Cherry blossoms on dark branches over navy night paper, painted by Codex (2026-12-06 redo; Alan: "you can't even
    see the branches, and the cherry blossoms look very bland"). The pale blossoms glow softly (the sheet's glow
    breathes); two layers of Codex's loose painted petals drift nose to tail at different speeds, swaying."""
    col = page("cherry_blossom-surface"); r, g, b = col[..., 0], col[..., 1], col[..., 2]
    save("cherry_blossom", col); save("cherry_blossom-glow", 0.7 * step(0.5, 0.75, r) * step(0.0, 0.08, r - b))
    petals = cut("cherry_blossom-petals", join=8, least=600)
    for name, count, lo, hi, seed in (("petals-slow", 30, 26, 36, 223), ("petals-fast", 12, 38, 50, 224)):   # few: "too much detail"
        c, a = scatter(petals, N, count, lo, hi, seed); c = c * np.array([1, 0.84, 0.9], np.float32)   # a deeper pink: pale petals read as white blobs
        save("cherry_blossom-" + name, squash(c), squash(a))

LOOP = 15                                                                                  # seconds for the three words, then round again
GRAFFITI = (("fly", 1, 0.2), ("fight", 2, 5.2), ("paper", 2, 10.2))                         # word, its middle letter (from 0), when it starts
RISE = 0.25                                                                                # a letter comes in this fast, hidden under its word's paint cloud
HEIGHT, ROOM = 2.4, 0.84                                                                    # a tall letter's full height in studs; a letter's share of its picture (the rest is haze)
def graffiti():
    """Spray paint on a plain concrete wall (third try, 2026-12-06; Alan: "it would look better if it looked like graffti
    was being sprayed on the skin in real time saying things like "Fly" "Fight" "Paper""). Codex painted the wall and
    the thirteen letters alone (three rows, one word each). A cloud of spray paint in the word's colour billows up over
    the word from its left end and hides it while the letters come in underneath; then the cloud stays where it is and
    slowly disappears from left to right, uncovering the letters one after another (Alan: "you dont see the words cause
    theres a cloud of spray paint and then it fades and the words are there", "revealing the word progressively not all
    at once", "the cloud is supposed to progressively disappear", not slide). The cloud is one puff a letter, cut from
    one cloud shaped to the whole word; the word holds and fades, then the next word starts. Where a
    word goes is fitted to each plane (graffiti_fit.py: whole words on every wings + body pair, a new place each time);
    the letters' sizes and offsets from the painted sheet go to that fit and into config/skin-motion.json."""
    import json, os, graffiti_fit
    save("graffiti", page("graffiti-surface"))                                             # a real graffiti wall, calmer and darker than the words (Alan: "the actual layer underneath the words, the actual like graffiti")
    letters, mids = cut("graffiti-letters", join=6, rows=3)
    per = HEIGHT / max(q.shape[0] for q in letters[:3]); gap = 6                            # "Fly": the F and l stand full height
    words, k = {}, 0
    for word, centre, start in GRAFFITI:
        n = len(word); row, at = letters[k:k + n], mids[k:k + n]; k += n
        widths = [q.shape[1] for q in row]
        xs = np.cumsum([0] + [(widths[i] + widths[i + 1]) / 2 + gap for i in range(n - 1)]); ys = np.array([m[1] for m in at])
        words[word] = {"centre": centre, "row": row, "start": start,
                       "letters": [(float((xs[i] - xs[centre]) * per), float((ys[i] - ys[centre]) * per), q.shape[1] * per, q.shape[0] * per) for i, q in enumerate(row)]}
    # FIT=saved: a change to the pictures only reuses the saved fit (the fit takes 7 minutes and comes out the same)
    fits = json.loads(ROOT_CFG.with_name("graffiti-fit.json").read_text(encoding="utf-8"))["fits"] if os.environ.get("FIT") == "saved" else \
        graffiti_fit.fit({w: {"centre": v["centre"], "letters": v["letters"]} for w, v in words.items()})
    layers = []
    for number, (word, v) in enumerate(words.items(), 1):
        row, L, n = v["row"], v["letters"], len(word); times = [v["start"] + 0.45 + 0.12 * i for i in range(n)]; end = v["start"] + 4.3
        x0, z0, tilt, size, opened, first, last = fits["wings_0"]["body_standard"]["words"][word][0]   # the starter plane's first place: where a plane the game cannot fit shows it
        offs = [[round(l[0], 3), round(l[1], 3), i + 1] for i, l in enumerate(L)]         # each letter: offset from the middle letter at full size, its number
        out_ = lambda o: -opened if o[2] < first else opened if o[2] > last else 0
        c, s_ = np.cos(np.radians(tilt)), np.sin(np.radians(tilt))
        spots = [[round(x0 + (o[0] * size + out_(o)) * c - o[1] * size * s_, 3), round(z0 + (o[0] * size + out_(o)) * s_ + o[1] * size * c, 3), tilt, size] for o in offs]
        hue = np.concatenate([q[..., :3][q[..., 3] > 0.9] for q in row]); hue = hue[(hue.max(1) - hue.min(1)) > 0.4].mean(0)
        rng = np.random.default_rng(len(word)); ex, ey = sprite(256); edge = step(1.0, 0.94, np.maximum(np.abs(ex), np.abs(ey)))   # see-through at the picture's edge
        dark = np.array([0.05, 0.04, 0.07], np.float32)
        for i, q in enumerate(row):
            name = "%s-%d" % (word, i + 1); lc, la = alone(q, 256, ROOM)
            # a dark sprayed shadow round the letter, so it stands out on a bright wall (Alan: "the paint isn't very bright ... more like graffiti, less like concrete")
            haze = np.clip(ndimage.gaussian_filter(la, 7) * 2.2, 0, 1) * 0.8 * (0.75 + 0.25 * rng.random(la.shape)) * edge
            out = la + (1 - la) * haze
            save("graffiti-" + name, (lc * la[..., None] + dark * (haze * (1 - la))[..., None]) / np.maximum(out, 1e-4)[..., None], out)
            layers.append({"name": name, "kind": "spray", "word": word, "n": number, "size": round(float(per * max(q.shape[:2]) / ROOM), 3), "loop": LOOP,
                           "at": [round(times[i], 2)], "spots": [spots[i]], "offs": [offs[i]], "rise": RISE, "grow": [1, 1], "solid": [0, 1],
                           "hold": round(end - times[i] - RISE, 2), "fade": 0.5})
        # The word's paint cloud: shaped to the word itself (its letters, swollen and blurred), solid over every letter,
        # lumpy at its edge, with fine specks thrown out round it. It is cut into one puff a letter, each reaching a little
        # over its neighbours: the puffs come on left to right, hide the word, and then fade out one after another from
        # the left, so the cloud stays put and disappears along the word.
        M, C = 1.2, 640                                                                     # studs of cloud beyond the letters; the whole cloud's width in px
        lo = min(l[0] - l[2] / 2 for l in L); hi = max(l[0] + l[2] / 2 for l in L); top = min(l[1] - l[3] / 2 for l in L); bot = max(l[1] + l[3] / 2 for l in L)
        cx, cy, side = (lo + hi) / 2, (top + bot) / 2, hi - lo + 2 * M; pps = C / side
        union = Image.new("L", (C, C), 0)
        for l, q in zip(L, row):
            box = per * max(q.shape[:2]) / ROOM * pps; one = Image.fromarray((alone(q, 256, ROOM)[1] * 255).astype(np.uint8)).resize((round(box), round(box)), Image.LANCZOS)
            at_ = (round(C / 2 + (l[0] - cx) * pps - box / 2), round(C / 2 + (l[1] - cy) * pps - box / 2)); union.paste(Image.fromarray(np.maximum(np.asarray(union.crop((at_[0], at_[1], at_[0] + one.width, at_[1] + one.height))), np.asarray(one))), at_)
        body = ndimage.gaussian_filter(ndimage.maximum_filter(np.asarray(union, np.float32) / 255, size=round(0.55 * pps)), 0.33 * pps)
        lumps = tnoise(C, C, 0.8 * pps, 300 + number)
        puff = np.clip((body - 0.55 * (1 - lumps) * (1 - body)) * 2.4, 0, 1)
        specks = np.clip(ndimage.gaussian_filter((rng.random((C, C)) < 0.04).astype(np.float32), 1.1) * 3.5, 0, 1) * np.clip(ndimage.gaussian_filter(body, 0.5 * pps) * 1.6, 0, 1)
        alpha = np.clip(puff + 0.6 * specks * (1 - puff), 0, 1)
        colour = mix(np.ones((C, C, 3), np.float32) * hue, np.ones((C, C, 3), np.float32), 0.12 + 0.4 * tnoise(C, C, 0.6 * pps, 400 + number))   # lighter and deeper billows: a cloud, not a flat blob
        P = HEIGHT + 2 * M; half = round(P * pps / 2); x, y = sprite(256); rim = step(1.0, 0.94, np.maximum(np.abs(x), np.abs(y)))   # a puff's own square, see-through at its edge
        pad = lambda a: np.pad(a, [(half, half), (half, half)] + [(0, 0)] * (a.ndim - 2))
        across = ((np.arange(C) + 0.5 - C / 2) / pps + cx)[None, :] + 0.9 * (tnoise(C, C, 0.9 * pps, 500 + number) - 0.5)   # each pixel's place along the word, studs, pushed about so a puff's sides are lumpy, not straight
        for i, l in enumerate(L):
            left = 1 if i == 0 else step(l[0] - l[2] / 2 - 1.1, l[0] - l[2] / 2 - 0.2, across)   # whole over its own letter, thinning over its neighbours; the word's two ends stay whole
            right = 1 if i == n - 1 else step(l[0] + l[2] / 2 + 1.1, l[0] + l[2] / 2 + 0.2, across)
            px_, py_ = round(C / 2 + (l[0] - cx) * pps) + half, round(C / 2 + (l[1] - cy) * pps) + half
            crop = lambda a: np.asarray(Image.fromarray((np.clip(pad(a)[py_ - half:py_ + half, px_ - half:px_ + half], 0, 1) * 255 + 0.5).astype(np.uint8)).resize((256, 256), Image.LANCZOS), np.float32) / 255
            save("graffiti-mist-%s-%d" % (word, i + 1), crop(colour), crop(alpha * left * right) * rim)
            layers.append({"name": "mist-%s-%d" % (word, i + 1), "kind": "spray", "word": word, "n": number, "size": round(P, 3), "loop": LOOP, "at": [round(v["start"] + 0.12 * i, 2)],
                           "spots": [spots[i]], "offs": [offs[i]], "rise": 0.45, "grow": [0.6, 1], "solid": [0, 1], "hold": round(0.75 + 0.18 * i, 2), "fade": 0.9})
    cfg = ROOT_CFG.read_text(encoding="utf-8"); i = cfg.index('"graffiti": {'); j = cfg.index("\n    }", i) + 6
    block = '"graffiti": {\n      "seconds": %d,\n      "layers": [\n' % LOOP + ",\n".join("        " + json.dumps(l) for l in layers) + "\n      ]\n    }"
    ROOT_CFG.write_text(cfg[:i] + block + cfg[j:], encoding="utf-8"); json.loads(ROOT_CFG.read_text(encoding="utf-8")); print("config/skin-motion.json graffiti:", len(layers), "layers")

SKINS = dict(lava=lava, galaxy=galaxy, slime=slime, holographic=holographic, glitch=glitch, thunderstorm=thunderstorm,
             circuit_board=circuit_board, comic_book=comic_book, treasure_map=treasure_map, chrome=chrome,
             cherry_blossom=cherry_blossom, graffiti=graffiti)
if __name__ == "__main__":
    for name in sys.argv[1:] or SKINS: SKINS[name]()
