"""Model sheet -> Blender model built from measured pieces (docs/decisions/2026-11-14-shape-skin-model-sheets.md). The
body is a loft through the sheet's outlines (side view: top and bottom, top/bottom views: width); parts that stick out
are tubes (horns) or faceted blades from measured numbers. A piece with a `color` is painted plainly (blades get dark
facet-edge lines) and lit flat, so its facets show like the sheet's plates; a body with `colors` gets scales and an
underside band. Anything without its own colour is painted by projecting the sheet: each spot from ONE view, the SIDE,
TOP, BOTTOM or FRONT view that faces it best and can see it (a depth test per view, so a horn never paints its picture
onto the head under it). That works on smooth bodies with art on their sides (the Shark), not on a crest of blades
(the Dragon: Alan, 2026-11-14, "unusable"). Bumps come from the colours' own lines (dark line = groove) as a normal map;
glow colours (eyes) become an emissive mask.

    python tools/art/sheet_model.py SPEC.json          (runs Blender, then writes the review picture)

SPEC (lengths in units of the skin's whole length: nose tip 0 -> tail tip 1; x along, y across, z up; picture
points in sheet pixels):
  sheet, out (folder), views {side, top, bottom, front, three_quarter: [x0, y0, x1, y1]}, review {view: box}
  (optional tighter crops of the sheet for review.jpg, e.g. just the head),
  body {from, to, stations, sides, round (2 ellipse, 1 diamond, 3+ boxier), mid (0..1, where the widest line sits
        between bottom and top; round and mid are one number or [[x, value], ...] along the body), end_point (true: the body's last station is kept as given, a tail ending in a point), round_under (optional: the
        lower half's own roundness, e.g. a ridged roof over upright walls and a flat floor), shoulder (optional, 8 sides: where the
        upper corner sits, [across, up] as shares of the half width and of the height above the widest line, one pair or
        [[x, across, up], ...] along the body: a flat deck narrower than the hull over walls that lean out), smooth (bool), top_line [[x, z], ...], width_line [[x, half width], ...]  (where a
        horn, crest, fin or wing joins, the drawn outline is not the body: over the line's span the body follows these
        points instead), bottom_line [[x, z], ...] (the same for the underside: a leg hanging below it), crown [a, b]  (over this span two ridges, up and out at 45 degrees, reach the DRAWN outline's
        top (side view) and width (top view): a crest of blades on a head, as a V seen from the front),
        extra_stations [x, ...] (more rings at these places; the shape between the usual rings is kept), bottom_exact [[x, z], ...] (over this
        span the underside follows these points exactly, unsmoothed, and the upper half stays as it was: a chin with a steep front),
        colors {scales, under, under_share, scale}  (optional: see body_paint)},
  parts [{name (unique), color [r, g, b] (optional), mirror (default true), and either
          spine [[x, y, z], ...], radius [r, ...] (one per spine point; or [across, up] pairs), sides, roll (degrees
          the section's top leans outwards: a blade lying on the head's sloped side), phase (degrees the section's
          corners are turned: 6 sides at phase 30 = a plate with a ridge on top and a thick upright rim), frame "carried"
          (each ring's section is carried on from the last one instead of being turned from straight up: for a wire that
          curls, which otherwise pinches where it runs straight up or doubles back)   (a tube), or
          kind "blade", base [x, y, z], tip [x, y, z], width, thick, facing [x, y, z] (optional; default: out from
          the head's middle line), or
          kind "plate", outline, tip, view, offset, tilt, thick (a traced plate: sheet_tools.plate, concept-to-blender
          skill), map (its number on the piece map), or
          kind "sheet", points [[x, y, z], ...] (round the outline), thick (one number, or one per point: a wing thicker at its root) (a thin closed slab with exactly that outline:
          a wing skin, a fin's web), color_under (optional: its downward faces' colour), or
          kind "stud", at [x, y, z], normal [x, y, z], radius, height, sides (default 6), sunk (how far its base sits in),
          both (optional: a twin on the slab's other face, that far back along the normal) (a bolt head: a low pyramid dome), or
          kind "grid", points [[[x, y, z], ...], ...] (rows of points), thick (a curved closed slab through those points, that
          thick along each point's own normal: a bellied sail, a waving flag; mirror defaults to false), or
          kind "fin", lead [[x, y, z], ...], trail [[x, y, z], ...] (station by station from the root to the tip: where the
          leading and the trailing edge are), thick [per station], ridge (share of the chord where it is thickest, default
          0.4) (a wing or fin with a diamond section and exactly that outline; a crease down each face), or
          kind "fan", hub [x, y, z], edge [[x, y, z], ...] (the outline from the front tip round the back edge to the
          root), bow [per edge point: how far its column bows forward, as the strut there does], bones [edge indexes
          where a strut ends], dip (how far the skin sags between two bones, most at the back edge), fold (true: a sharp crease down the middle of each bay instead of a round sag; crease_shade, crease_width paint it dark; fold_shade lights one plane and shades the other), thick [at the hub,
          at the edge], rows [shares of the way out], ripples (per bay), ripple_gain, grain, grain_size, bone_shade (with bay, bone_half, shade_width) (a wing membrane
          stretched over its struts: sagging bays, painted tension ripples fanning out to the edge and a fine hide grain);
          a tube may have breaks [point indexes]: a new closed shell starts at each (a horn's rings, each tucked into
          the one before);
          any part without a colour: paint [views] (paint it from these views only, each face from the one it faces: a
          fin ["side"], a wing ["top", "bottom"]; without it a triangle part-hidden behind the body took another view's paint);
          any part: unseen [views] (views whose picture does not draw this piece, so it hides nothing from them: wings
          the side view leaves out must not cut a strip out of the flank's paint);
          any part: texel (its texel density against the rest, e.g. 1.6 for a wing the player looks at most);
          any plain-colour part: smooth (true: smooth-shaded, one plain colour, no facet lines), scales (true: painted with the body's scales, a leg), lines [[[x, y], [x, y]], ...] with
          line_width and line_gain (lines painted on it as seen from above: a wing's leaf veins)}],
  cut (optional pixels: the sheet's drawings of built pieces are cut out of the painted skin, this much wider),
  sun, ambient (optional render light strengths, default 1.5 and 1.0: plain-colour pieces want about 3.5 and 0.45),
  specular (optional, 0..1, default Blender's 0.5: how much the preview's surface mirrors the fill light; lower it for matt wood, whose darks the mirror lifts to grey),
  glow [[r, g, b, tolerance]] (sheet colours that glow), tex (texture size), camera {yaw, pitch} (three-quarter view,
  degrees: yaw 0 = from the side, 90 = from the front; pitch above level), front_scale (optional px per length),
  paint (optional list of the views to paint from, default all four: leave out one drawn unlike the others),
  bias (optional {view: head start}, default {"side": 0.25}: how much longer the side view keeps a spot before the top or
  bottom view takes it; lower it when the side picture's edge shading smears onto a belly),
  facets (optional {light, dark, line, width, highlight, angle}: plain-colour pieces get painted facet shading and
  dark crease lines; with highlight (0..1) the raised edges get a light line instead and only the inward creases a dark one),
  ao (optional {distance, strength, tint [r, g, b] 0..1, samples, spare_glow (default true: what glows keeps its colour), normalize (a percentile, e.g. 75: surfaces at least that open get no shadow)}: Blender bakes how hidden each spot is from open sky
  within `distance` and that is multiplied into the colour picture: dark crevices where pieces overlap or meet the skin),
  grade (optional {saturation, contrast (about mid grey), black (0..0.1: the darkest tones pulled down to black), gain (below 1: darker)}:
  applied to the whole colour picture last, after the crevice shadows),
  uv (optional {angle, margin, upright}: the unwrap's angle limit in degrees, default 40, and the gap between islands, default 0.01;
  upright true: every island is turned so the model's nose-to-tail line runs the same way in the picture and the packing never turns
  one (no pieces laid a quarter turn from each other round a middle: the pinwheel look Roblox's picture checker can misread);
  focus [{box [[x0, x1], [y0, y1], [z0, z1]], facing [x, y, z], min (default 0.35), texel}]: the body's faces in the box that face
  that way become one island of their own, seen along that facing, at `texel` times the usual density: a chin's steep front),
  only (optional list of map numbers: build just those pieces on the body, one module at a time, for the close-up
  check of the concept-to-blender skill),
  paint_script (optional path to a Python file with paint(P, N, colour, ctx) -> colour: called for every batch of the body's
  texels after the sheet's paint (P: points, far side mirrored to y >= 0; N: normals; ctx: sample, to_pic, spec, X, zt, zb,
  zm, wt, wb, out, piece). For art that must follow the surface, such as a band wrapped round a corner, where projecting smears),
  paint_script_pieces (optional, true: the painter is also called for every piece painted from the sheet, ctx["piece"] = its name),
  paint_script_all (optional, true: and for every plain-colour piece, after its own colour and facet shading: grit and shine on plates).
"""
import json, math, os, subprocess, sys

BLENDER = "D:/Blender/blender.exe"
HERE = os.path.abspath(__file__)

# ------------------------------------------------------------------ plain-Python side: run Blender, then compose
if __name__ == "__main__" and "bpy" not in sys.modules:
    try:
        import bpy  # noqa: F401  (inside Blender the import works and we fall through)
    except ImportError:
        from PIL import Image, ImageDraw, ImageFont
        spec_path = os.path.abspath(sys.argv[1]); spec = json.load(open(spec_path, encoding="utf-8"))
        subprocess.run([BLENDER, "-b", "--factory-startup", "--python", HERE, "--", spec_path], check=True)
        out = spec["out"]; sheet = Image.open(spec["sheet"]).convert("RGB")
        F = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 30)
        rows = []
        for view in ("three_quarter", "side", "top", "front", "bottom"):
            r = os.path.join(out, "render-%s.png" % view)
            if not os.path.exists(r): continue
            a = sheet.crop(tuple(spec.get("review", {}).get(view, spec["views"][view]))); b = Image.open(r).convert("RGB")
            h = 360; a = a.resize((round(a.width * h / a.height), h)); b = b.resize((round(b.width * h / b.height), h))
            rows.append((view, a, b))
        W = 40 + max(a.width + b.width for _, a, b in rows) + 80; H = sum(420 for _ in rows) + 40
        im = Image.new("RGB", (W, H), (238, 233, 221)); d = ImageDraw.Draw(im); y = 20
        for view, a, b in rows:
            d.text((40, y), "%s: sheet (left), model (right)" % view.replace("_", "-"), font=F, fill=(30, 30, 34))
            im.paste(a, (40, y + 45)); im.paste(b, (40 + a.width + 40, y + 45)); y += 420
        im.save(os.path.join(out, "review.jpg"), quality=92); print(os.path.join(out, "review.jpg"), im.size)
        sys.exit(0)

# ------------------------------------------------------------------ Blender side
import bmesh, bpy
import numpy as np
from mathutils import Vector

spec = json.load(open(sys.argv[sys.argv.index("--") + 1], encoding="utf-8"))
if spec.get("only"): spec["parts"] = [p for p in spec.get("parts", []) if p.get("map") in spec["only"]]   # one module alone on the body
OUT = os.path.abspath(spec["out"]); os.makedirs(OUT, exist_ok=True); TEX = spec.get("tex", 1024)
for o in list(bpy.data.objects): bpy.data.objects.remove(o)        # the factory scene's cube would hide the model

def load_rgb(path):
    img = bpy.data.images.load(os.path.abspath(path)); w, h = img.size
    px = np.empty(w * h * 4, np.float32); img.pixels.foreach_get(px)
    return px.reshape(h, w, 4)[::-1, :, :3].copy()          # rows from the top, sRGB 0..1

SHEET = load_rgb(spec["sheet"])
BG = np.median(np.concatenate([SHEET[:20, :20].reshape(-1, 3), SHEET[:20, -20:].reshape(-1, 3)]), 0)
MASK = np.abs(SHEET - BG).sum(-1) > 0.12

def grow(img, done, steps):
    """Spread colours from the done pixels into their empty neighbours, one pixel per step (in place)."""
    for _ in range(steps):
        acc = np.zeros_like(img); cnt = np.zeros(done.shape)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            sd = np.roll(done, (dy, dx), (0, 1)); acc += np.roll(img, (dy, dx), (0, 1)) * sd[..., None]; cnt += sd
        g = (~done) & (cnt > 0); img[g] = acc[g] / cnt[g, None]; done |= g

def view_mask(v):
    """The view's outline with its holes filled: background is only what the box edge reaches through
    background-grey pixels (cream bellies and white teeth are close to the grey and would leave holes)."""
    x0, y0, x1, y1 = spec["views"][v]; bgc = ~MASK[y0:y1, x0:x1]; reach = np.zeros_like(bgc)
    for s in (np.s_[0, :], np.s_[-1, :], np.s_[:, 0], np.s_[:, -1]): reach[s] = bgc[s]
    while True:
        g = reach.copy(); g[1:] |= reach[:-1]; g[:-1] |= reach[1:]; g[:, 1:] |= reach[:, :-1]; g[:, :-1] |= reach[:, 1:]
        g &= bgc
        if (g == reach).all(): break
        reach = g
    m = np.zeros_like(MASK); m[y0:y1, x0:x1] = ~reach; return m

VM = {v: view_mask(v) for v in ("side", "top", "bottom", "front")}
SB = SHEET.copy(); inside = np.logical_or.reduce(list(VM.values()))
for _ in range(3):                 # skip the thin white halo the sheets draw round every shape
    inside = inside & np.roll(inside, 1, 0) & np.roll(inside, -1, 0) & np.roll(inside, 1, 1) & np.roll(inside, -1, 1)
grow(SB, inside, 16)               # colours run past each outline: a model edge a pixel out never gets grey or halo

# ---- each view's frame: nose tip and length in pixels from the outline (side, top, bottom); front by height
FR = {}
for v in ("side", "top", "bottom"):
    m = VM[v]; ys, xs = np.nonzero(m)
    nose_x, tail_x = xs.min(), xs.max(); nose_y = ys[xs <= nose_x + 2].mean()
    FR[v] = dict(x=float(nose_x), y=float(nose_y), L=float(tail_x - nose_x), m=m)
mside = FR["side"]["m"]; ys, xs = np.nonzero(mside)
Z_MAX = (FR["side"]["y"] - ys.min()) / FR["side"]["L"]; Z_MIN = (FR["side"]["y"] - ys.max()) / FR["side"]["L"]
mf = VM["front"]; ys, xs = np.nonzero(mf)
SF = spec.get("front_scale") or (ys.max() - ys.min()) / (Z_MAX - Z_MIN)
FR["front"] = dict(x=(xs.min() + xs.max()) / 2.0, y=ys.max() + Z_MIN * SF, L=SF, m=mf)

def to_pic(v, P):
    """Model points (n, 3) -> picture pixels (n, 2) and depth towards the viewer (n,)."""
    f = FR[v]; X, Y, Z = P[:, 0], P[:, 1], P[:, 2]
    if v == "side": return np.stack([f["x"] + X * f["L"], f["y"] - Z * f["L"]], 1), Y
    if v == "top": return np.stack([f["x"] + X * f["L"], f["y"] + Y * f["L"]], 1), Z
    if v == "bottom": return np.stack([f["x"] + X * f["L"], f["y"] - Y * f["L"]], 1), -Z
    return np.stack([f["x"] + Y * f["L"], f["y"] - Z * f["L"]], 1), -X        # front: seen from the nose

# ---- outline profiles along the body
def runs_profile(v, X, axis):
    """For each station: the extent of the biggest outline run in that picture column (model units)."""
    f = FR[v]; lo, hi = [], []
    for x in X:
        col = f["m"][:, int(round(f["x"] + x * f["L"]))]; idx = np.nonzero(col)[0]
        if len(idx) == 0: lo.append(np.nan); hi.append(np.nan); continue
        cuts = np.split(idx, np.nonzero(np.diff(idx) > 1)[0] + 1); r = max(cuts, key=len)
        lo.append(r.min()); hi.append(r.max())
    lo, hi = np.array(lo, float), np.array(hi, float)
    return (f["y"] - lo) / f["L"], (f["y"] - hi) / f["L"]       # picture rows -> up (side) / across (top, bottom)

def line(X, arr, pts):
    """Over the span of pts ([[x, value], ...]) the profile follows the points instead of the drawn outline."""
    if not pts: return arr
    p = np.array(pts, float); k = (X >= p[0, 0]) & (X <= p[-1, 0]); arr = arr.copy()
    arr[k] = np.interp(X[k], p[:, 0], p[:, 1]); return arr

def smooth1(a, n=2):
    k = np.ones(2 * n + 1) / (2 * n + 1); p = np.pad(a, n, mode="edge"); return np.convolve(p, k, "valid")

B = spec["body"]; NS, NK = B["stations"], B["sides"]
X = np.linspace(max(B["from"], 0.002), B["to"], NS)
zt0, zb = runs_profile("side", X, 0)                               # the outline as drawn (horns, crest and all)
wt_hi, wt_lo = runs_profile("top", X, 0); wt0 = np.maximum(abs(wt_hi), abs(wt_lo))
wb_hi, wb_lo = runs_profile("bottom", X, 0); wb = np.maximum(abs(wb_hi), abs(wb_lo))
raw = [line(X, zt0, B.get("top_line")), line(X, zb, B.get("bottom_line")), line(X, wt0, B.get("width_line")), line(X, wb, B.get("width_line"))]
zt, zb, wt, wb = (smooth1(a) for a in raw)
if B["from"] <= 0.002:                                             # a nose tip stays a point: smoothing must not blunt it
    for a, r in zip((zt, zb, wt, wb), raw): a[0] = r[0]; a[1] = (r[0] + r[1] + r[2]) / 3
if B.get("end_point"):                                             # the same for a tail that ends in a point
    for a, r in zip((zt, zb, wt, wb), raw): a[-1] = r[-1]; a[-2] = (r[-1] + r[-2] + r[-3]) / 3
zc, wc = smooth1(zt0, 1), smooth1(wt0, 1); CR = B.get("crown")
along = lambda v: np.interp(X, *np.array(v, float).T) if isinstance(v, list) else np.full(NS, float(v))   # one number, or [[x, value], ...]
zm = zb + along(B.get("mid", 0.5)) * (zt - zb); RR = along(B.get("round", 2.0)); RU = along(B.get("round_under", B.get("round", 2.0)))
if B.get("extra_stations") or B.get("bottom_exact"):     # more rings where the shape turns sharply (a chin's front); the rest keeps its shape
    X2 = np.unique(np.concatenate([X, np.array(B.get("extra_stations", []), float)])); X2 = X2[(X2 >= X[0]) & (X2 <= X[-1])]
    zt, zb, wt, wb, zc, wc, zm, RR = (np.interp(X2, X, a) for a in (zt, zb, wt, wb, zc, wc, zm, RR)); X = X2; NS = len(X)
    RU = along(B.get("round_under", B.get("round", 2.0)))        # read again at the new rings (a chin's own roundness)
    if B.get("bottom_exact"):                                     # the underside follows these points exactly; the upper half is untouched
        p = np.array(B["bottom_exact"], float); k = (X >= p[0, 0]) & (X <= p[-1, 0]); zb[k] = np.interp(X[k], p[:, 0], p[:, 1])

V, Fc, PART = [], [], []
def sp(c, e): return np.sign(c) * abs(c) ** (2.0 / e)
SH = B.get("shoulder")
if SH: SH = np.array(SH if isinstance(SH[0], list) else [[0, *SH], [1, *SH]], float); SHA, SHU = np.interp(X, SH[:, 0], SH[:, 1]), np.interp(X, SH[:, 0], SH[:, 2])
rings = []
if B["from"] <= 0.002: V.append((0.0, 0.0, float(zm[0]))); tip = 0
for i, x in enumerate(X):
    ring = []
    for j in range(NK):
        th = math.pi / 2 + 2 * math.pi * j / NK; c, s = math.cos(th), math.sin(th); R = RR[i] if s >= 0 else RU[i]
        y = (wt[i] if s >= 0 else wb[i]) * sp(c, R)
        z = zm[i] + sp(s, R) * ((zt[i] - zm[i]) if s >= 0 else (zm[i] - zb[i]))
        if SH is not None and j in (NK // 8, NK - NK // 8): y = math.copysign(wt[i] * SHA[i], y); z = zm[i] + SHU[i] * (zt[i] - zm[i])
        f = min(x - CR[0], CR[1] - x) / 0.04 if CR else 0                  # fades in and out over 0.04, no step
        if f > 0 and j in (NK // 8, NK - NK // 8):     # the crest's two ridges, up and out (split into a top ridge for
            f = min(f, 1.0)                           # height and a side one for width was worse: it smeared the eye)
            y = math.copysign(abs(y) + f * max(wc[i] - abs(y), 0), y); z += f * max(zc[i] - z, 0)
        ring.append(len(V)); V.append((float(x), float(y), float(z)))
    rings.append(ring)
if B["from"] <= 0.002:
    for j in range(NK): Fc.append((tip, rings[0][(j + 1) % NK], rings[0][j])); PART.append("body")
for a, b in zip(rings, rings[1:]):
    for j in range(NK): Fc.append((a[j], a[(j + 1) % NK], b[(j + 1) % NK], b[j])); PART.append("body")
Fc.append(tuple(rings[-1])); PART.append("body")                 # cap the back (the head test stops at the neck)

def tube(name, spine, radius, sides, mirror, roll=0.0, phase=0.0, carried=False):
    for sgn in ((1, -1) if mirror else (1,)):
        cr, sr = math.cos(math.radians(roll)), math.sin(math.radians(roll)) * sgn
        pts = [np.array((p[0], p[1] * sgn, p[2])) for p in spine]; rs = []
        for k, p in enumerate(pts):
            t = (pts[min(k + 1, len(pts) - 1)] - pts[max(k - 1, 0)]); t /= np.linalg.norm(t)
            u = np.cross(t, (0, 0, 1)); u = u / np.linalg.norm(u) if np.linalg.norm(u) > 1e-6 else np.array((0, 1, 0))
            if carried and k: u = u0 - t * (u0 @ t); u /= np.linalg.norm(u)     # the last ring's section carried on: a curl that turns straight up or doubles back keeps its section
            u0 = u; w = np.cross(u, t); r = radius[k]; ry, rz = (r, r) if np.isscalar(r) else r
            u, w = u * cr + w * sr, w * cr - u * sr              # roll: the section's top leans outwards
            ring = []
            for j in range(sides):
                th = 2 * math.pi * j / sides + math.radians(phase); q = p + u * ry * math.cos(th) + w * rz * math.sin(th)
                ring.append(len(V)); V.append(tuple(map(float, q)))
            rs.append(ring)
        for a, b in zip(rs, rs[1:]):
            for j in range(sides):
                f = (a[j], a[(j + 1) % sides], b[(j + 1) % sides], b[j]); Fc.append(f if sgn > 0 else f[::-1]); PART.append(name)
        Fc.append(tuple(rs[0][::-1]) if sgn > 0 else tuple(rs[0])); PART.append(name)
        Fc.append(tuple(rs[-1]) if sgn > 0 else tuple(rs[-1][::-1])); PART.append(name)

def blade(name, base, tip, width, thick, facing, mirror):
    """A faceted leaf-shaped plate (a crest blade, a cheek guard, an eye): a ridge down the middle, widest a third of
    the way from the base. It lies with its face out from the head's middle line, or towards `facing`."""
    for sgn in ((1, -1) if mirror else (1,)):
        b, t = np.array(base, float), np.array(tip, float); b[1] *= sgn; t[1] *= sgn
        ax = t - b; L = np.linalg.norm(ax); ax /= L; c = (b + t) / 2
        n = np.array(facing, float) * (1, sgn, 1) if facing else np.array((0, c[1], c[2] - np.interp(c[0], X, zm)))
        n -= ax * (n @ ax); n /= np.linalg.norm(n); w = np.cross(ax, n); m = b + ax * L * 0.35
        ids = []
        for q in (b, m + w * width / 2, t, m - w * width / 2, m + n * thick, m - n * thick * 0.4):
            ids.append(len(V)); V.append(tuple(map(float, q)))
        B_, R, T, Lf, up, dn = ids
        for f in ((B_, R, up), (R, T, up), (T, Lf, up), (Lf, B_, up), (R, B_, dn), (T, R, dn), (Lf, T, dn), (B_, Lf, dn)):
            Fc.append(f); PART.append(name)

def sheet(name, points, thick, mirror):
    """A thin closed slab with exactly the given outline (wing skin, fin web): 3D points round the outline, `thick` across."""
    for sgn in ((1, -1) if mirror else (1,)):
        P = np.array(points, float) * (1, sgn, 1); n = np.zeros(3)
        for a, b in zip(P, np.roll(P, -1, 0)): n += np.cross(a, b)             # the outline's own normal (Newell)
        n /= np.linalg.norm(n); k = len(P); i0 = len(V); th = np.broadcast_to(np.array(thick, float).reshape(-1, 1), (k, 1))   # one thickness, or one per point
        V.extend(map(tuple, (P + n * th / 2).tolist())); V.extend(map(tuple, (P - n * th / 2).tolist()))
        Fc.append(tuple(range(i0, i0 + k))); Fc.append(tuple(range(i0 + 2 * k - 1, i0 + k - 1, -1))); PART.extend([name] * 2)
        for j in range(k): Fc.append((i0 + j, i0 + k + j, i0 + k + (j + 1) % k, i0 + (j + 1) % k)); PART.append(name)

def stud(name, at, normal, radius, height, sides, mirror, sunk, both=0.0):
    """A bolt head: a low closed pyramid dome with `sides` sides, its base sunk into what it sits on. both > 0: a twin on
    the slab's other face, that far back along the normal (a bolt through a wing or fin)."""
    n0 = np.array(normal, float); n0 /= np.linalg.norm(n0); c0 = np.array(at, float)
    for sgn in ((1, -1) if mirror else (1,)):
        for c, n in ((c0, n0), (c0 - n0 * both, -n0))[:2 if both else 1]:
            c = c * (1, sgn, 1); n = n * (1, sgn, 1)
            u = np.cross(n, (0, 0, 1) if abs(n[2]) < 0.9 else (1, 0, 0)); u /= np.linalg.norm(u); w = np.cross(n, u); ring = []
            for j in range(sides):
                th = 2 * math.pi * j / sides; ring.append(len(V)); V.append(tuple(map(float, c - n * sunk + (u * math.cos(th) + w * math.sin(th)) * radius)))
            V.append(tuple(map(float, c + n * height)))
            for j in range(sides): Fc.append((ring[j], ring[(j + 1) % sides], len(V) - 1)); PART.append(name)
            Fc.append(tuple(ring[::-1])); PART.append(name)

def grid(name, rows, thick, mirror):
    """A curved closed slab (a sail, a flag): rows of 3D points, `thick` across, along each point's own normal."""
    for sgn in ((1, -1) if mirror else (1,)):
        P = np.array(rows, float) * (1, sgn, 1); R, C = P.shape[:2]
        n = np.cross(np.gradient(P, axis=1), np.gradient(P, axis=0)); n /= np.linalg.norm(n, axis=2, keepdims=True)
        i0 = len(V); V.extend(map(tuple, (P + n * thick / 2).reshape(-1, 3).tolist())); V.extend(map(tuple, (P - n * thick / 2).reshape(-1, 3).tolist()))
        at = lambda r, c, s: i0 + s * R * C + r * C + c
        for r in range(R - 1):
            for c in range(C - 1):
                Fc.append((at(r, c, 0), at(r, c + 1, 0), at(r + 1, c + 1, 0), at(r + 1, c, 0))); Fc.append((at(r, c, 1), at(r + 1, c, 1), at(r + 1, c + 1, 1), at(r, c + 1, 1))); PART.extend([name] * 2)
        rim = [(r, 0) for r in range(R)] + [(R - 1, c) for c in range(1, C)] + [(r, C - 1) for r in range(R - 2, -1, -1)] + [(0, c) for c in range(C - 2, 0, -1)]
        for (r0, c0), (r1, c1) in zip(rim, rim[1:] + rim[:1]): Fc.append((at(r0, c0, 0), at(r0, c0, 1), at(r1, c1, 1), at(r1, c1, 0))); PART.append(name)

def fin(name, lead, trail, thick, ridge, mirror):
    """A fin or wing with a diamond section: station by station a leading-edge point, a trailing-edge point and the
    thickness there, thickest at `ridge` of the chord, so a crease runs down each face like folded paper."""
    for sgn in ((1, -1) if mirror else (1,)):
        A = np.array(lead, float) * (1, sgn, 1); Bt = np.array(trail, float) * (1, sgn, 1); n = np.zeros(3)
        loop = np.concatenate([A, Bt[::-1]])
        for a, b in zip(loop, np.roll(loop, -1, 0)): n += np.cross(a, b)             # the outline's own normal (Newell)
        n /= np.linalg.norm(n); rs = []
        for a, b, t in zip(A, Bt, thick):
            m = a + (b - a) * ridge; rs.append(list(range(len(V), len(V) + 4)))
            V.extend(tuple(map(float, q)) for q in (a, m + n * t / 2, b, m - n * t / 2))
        for a, b in zip(rs, rs[1:]):
            for j in range(4): Fc.append((a[j], a[(j + 1) % 4], b[(j + 1) % 4], b[j])); PART.append(name)
        Fc.append(tuple(rs[0][::-1])); Fc.append(tuple(rs[-1])); PART.extend([name] * 2)

FANV = {}                                             # fan vertices: (column, counted in bays, times t; t = share of the way out)
def fan(name, hub, edge, bow, bones, dip, thick, rows, mirror, fold=False):
    """A wing membrane stretched over its struts: a column runs from the hub to each outline point, bowed forward
    by bow * 4t(1 - t) at share t of the way out, as the strut that ends there is; rows at the given shares of the way out. Between two bones the
    skin sags by `dip` (most at the back edge); it thins from thick[0] at the hub to thick[1] at the edge."""
    n, R = len(edge), len(rows); colm = []
    for j in range(n):                                # whole numbers on the bones, shares of the bay between
        a = max(b for b in bones if b <= j); nxt = [b for b in bones if b > j]
        colm.append(bones.index(a) + ((j - a) / (nxt[0] - a) if nxt else 0.0))
    for sgn in ((1, -1) if mirror else (1,)):
        m = np.array((1, sgn, 1)); H = np.array(hub, float) * m; i0 = len(V)
        for s in (1, -1): FANV[len(V)] = (0.0, 0.0); V.append(tuple(map(float, H + (0, 0, s * thick[0] / 2))))
        for j in range(n):
            E = np.array(edge[j], float) * m; bv = np.array((-0.5, sgn, 0)) * bow[j]
            for t in rows:
                P = H + (E - H) * t + bv * 4 * t * (1 - t)                                  # bowed like a drawn rib
                u = colm[j] % 1; z = -dip * ((1 - abs(2 * u - 1)) if fold else math.sin(math.pi * u)) * t      # fold: two flat planes meeting in a crease
                th = thick[0] + (thick[1] - thick[0]) * t
                for s in (1, -1): FANV[len(V)] = (colm[j] * t, t); V.append((float(P[0]), float(P[1]), float(P[2] + z + s * th / 2)))
        at = lambda j, r, s: i0 + 2 + (j * R + r) * 2 + s                                  # s: 0 top, 1 underside
        for s in (0, 1):
            for j in range(n - 1):
                Fc.append((i0 + s, at(j, 0, s), at(j + 1, 0, s))); PART.append(name)
                for r in range(R - 1): Fc.append((at(j, r, s), at(j, r + 1, s), at(j + 1, r + 1, s), at(j + 1, r, s))); PART.append(name)
        for j in range(n - 1): Fc.append((at(j, R - 1, 0), at(j, R - 1, 1), at(j + 1, R - 1, 1), at(j + 1, R - 1, 0))); PART.append(name)
        for j in (0, n - 1):                                                               # the front edge and the root
            Fc.append((i0, i0 + 1, at(j, 0, 1), at(j, 0, 0))); PART.append(name)
            for r in range(R - 1): Fc.append((at(j, r, 0), at(j, r, 1), at(j, r + 1, 1), at(j, r + 1, 0))); PART.append(name)

sys.path.insert(0, os.path.join(os.path.dirname(HERE), "../../.claude/skills/concept-to-blender"))
import sheet_tools                                                  # traced plates (concept-to-blender skill)
for p in spec.get("parts", []):
    if p.get("kind") == "blade":
        blade(p["name"], p["base"], p["tip"], p["width"], p.get("thick", p["width"] * 0.25), p.get("facing"), p.get("mirror", True))
    elif p.get("kind") == "plate":                                  # a traced outline (sheet_tools.py pieces)
        new = sheet_tools.plate(V, Fc, p["outline"], p["tip"], p.get("view", "side"), p.get("offset", 0.0),
                                p.get("thick", 0.004), p.get("ridge", 0.35), p.get("tilt", 0.0), mirror=p.get("mirror", True))
        PART.extend([p["name"]] * len(new))
    elif p.get("kind") == "fin": fin(p["name"], p["lead"], p["trail"], p["thick"], p.get("ridge", 0.4), p.get("mirror", True))
    elif p.get("kind") == "grid": grid(p["name"], p["points"], p.get("thick", 0.004), p.get("mirror", False))
    elif p.get("kind") == "sheet": sheet(p["name"], p["points"], p.get("thick", 0.004), p.get("mirror", True))
    elif p.get("kind") == "stud": stud(p["name"], p["at"], p["normal"], p["radius"], p["height"], p.get("sides", 6), p.get("mirror", True), p.get("sunk", 0.001), p.get("both", 0.0))
    elif p.get("kind") == "fan": fan(p["name"], p["hub"], p["edge"], p["bow"], p["bones"], p.get("dip", 0.0), p["thick"], p.get("rows", [0.5, 1.0]), p.get("mirror", True), p.get("fold", False))
    else:
        cuts = [0] + list(p.get("breaks", [])) + [len(p["spine"])]                   # each stretch its own closed shell
        for a, b in zip(cuts, cuts[1:]): tube(p["name"], p["spine"][a:b], p["radius"][a:b], p.get("sides", 6), p.get("mirror", True), p.get("roll", 0.0), p.get("phase", 0.0), p.get("frame") == "carried")
PSPEC = {p["name"]: p for p in spec.get("parts", [])}; PNAMES = ["body"] + list(PSPEC)

me = bpy.data.meshes.new("skin"); me.from_pydata(V, [], Fc); me.update()
for poly, nm in zip(me.polygons, PART): poly.material_index = PNAMES.index(nm)    # survives triangulating: the part
ob = bpy.data.objects.new("skin", me); bpy.context.scene.collection.objects.link(ob)
bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bmesh.ops.triangulate(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
for poly in me.polygons:      # pieces with a plain colour are faceted (flat lit facets, like the sheets' gold plates)
    nm = PNAMES[poly.material_index]
    poly.use_smooth = bool(B.get("smooth", False)) if nm == "body" else PSPEC[nm].get("smooth", not PSPEC[nm].get("color"))
TPART = np.array([p.material_index for p in me.polygons]); SMOOTH = np.array([p.use_smooth for p in me.polygons])
np.savez(os.path.join(OUT, "mesh.npz"), V=np.array([v.co[:] for v in me.vertices]), T=np.array([p.vertices[:] for p in me.polygons]),
         part=TPART, names=np.array(PNAMES), map=np.array([0] + [PSPEC[n].get("map", 0) for n in PNAMES[1:]]))  # sheet_tools.py views
for poly in me.polygons: poly.material_index = 0                                  # one material, one texture
for o in bpy.data.objects: o.select_set(o is ob)
bpy.context.view_layer.objects.active = ob
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
UVS = spec.get("uv", {})                 # fewer, bigger islands (a higher angle) leave more of the picture for the large surfaces
bpy.ops.uv.smart_project(angle_limit=math.radians(UVS.get("angle", 40)), island_margin=UVS.get("margin", 0.01), area_weight=0.0, correct_aspect=True)
PACK = dict(margin=UVS.get("margin", 0.01), rotate=not UVS.get("upright"))
if UVS.get("upright"):                   # every island the same way up: the model's x (else z, else y) runs along the picture's u
    from bpy_extras import mesh_utils
    bpy.ops.object.mode_set(mode="OBJECT"); uvl = me.uv_layers.active.data
    for isl in mesh_utils.mesh_linked_uv_islands(me):
        li = [l for f in isl for l in me.polygons[f].loop_indices]; P = np.array([me.vertices[me.loops[l].vertex_index].co[:] for l in li]); Q = np.array([uvl[l].uv[:] for l in li])
        qm = Q.mean(0); A = np.linalg.lstsq(P - P.mean(0), Q - qm, rcond=None)[0].T; top = np.linalg.svd(A, compute_uv=False)[0]
        g = next((A @ d for d in np.eye(3)[[0, 2, 1]] if np.linalg.norm(A @ d) >= 0.5 * top), A[:, 0]); a = -math.atan2(g[1], g[0])
        Q = (Q - qm) @ np.array([[math.cos(a), math.sin(a)], [-math.sin(a), math.cos(a)]]) + qm
        for l, q in zip(li, Q): uvl[l].uv = q
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.select_all(action="SELECT"); bpy.ops.uv.pack_islands(**PACK)
if any(p.get("texel") for p in spec.get("parts", [])):       # a part's "texel": its share of the picture, times this (a hero surface: 1.6)
    bpy.ops.object.mode_set(mode="OBJECT"); uvl = me.uv_layers.active.data
    for poly, k in zip(me.polygons, TPART):
        f = PSPEC[PNAMES[k]].get("texel", 1.0) if k else 1.0
        if f != 1.0:
            for li in poly.loop_indices: uvl[li].uv = uvl[li].uv * f
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.pack_islands(**PACK)
for fo in UVS.get("focus", []):         # a small steep patch of the body (a chin's front) gets its own island, seen along its own facing, at `texel` times the density
    bpy.ops.object.mode_set(mode="OBJECT"); uvl = me.uv_layers.active.data; b0, b1 = np.array(fo["box"], float).T; fd = np.array(fo["facing"], float); fd /= np.linalg.norm(fd)
    pick = [poly for poly in me.polygons if TPART[poly.index] == 0 and (np.array(poly.center) >= b0).all() and (np.array(poly.center) <= b1).all() and np.array(poly.normal) @ fd >= fo.get("min", 0.35)]
    ids = {poly.index for poly in pick}; a3 = sum(poly.area for poly in me.polygons if poly.index not in ids); au = 0.0
    for poly in me.polygons:
        if poly.index not in ids: q = np.array([uvl[li].uv[:] for li in poly.loop_indices]); au += abs(np.cross(q[1] - q[0], q[2] - q[0])) / 2
    e1 = np.array((0.0, 1.0, 0.0)); e2 = np.cross(fd, e1); k = math.sqrt(au / a3) * fo.get("texel", 2.0)
    for poly in pick:
        for li, vi in zip(poly.loop_indices, poly.vertices): co = np.array(me.vertices[vi].co); uvl[li].uv = (co @ e1 * k, co @ e2 * k)
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.pack_islands(**PACK); print("uv focus:", len(pick), "triangles at", fo.get("texel", 2.0), "times the density")
bpy.ops.object.mode_set(mode="OBJECT")
Vn = np.array([v.co[:] for v in me.vertices]); Tri = np.array([p.vertices[:] for p in me.polygons])
UV = np.array([[me.uv_layers.active.data[li].uv[:] for li in p.loop_indices] for p in me.polygons])
VN = np.array([v.normal[:] for v in me.vertices])
FAN = np.zeros((len(Vn), 2))
if FANV: FAN[list(FANV)] = list(FANV.values())

# ---- painting
def raster(tri2, W, H):
    """Pixels inside triangle tri2 (3, 2) on a W x H grid: (ys, xs, barycentric (n, 3))."""
    x0, y0 = np.maximum(np.floor(tri2.min(0) - 1).astype(int), 0); x1, y1 = np.minimum(np.ceil(tri2.max(0) + 1).astype(int), (W, H))
    if x1 <= x0 or y1 <= y0: return None
    xs, ys = np.meshgrid(np.arange(x0, x1) + 0.5, np.arange(y0, y1) + 0.5)
    a, b, c = tri2; den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
    if abs(den) < 1e-12: return None
    l0 = ((b[1] - c[1]) * (xs - c[0]) + (c[0] - b[0]) * (ys - c[1])) / den
    l1 = ((c[1] - a[1]) * (xs - c[0]) + (a[0] - c[0]) * (ys - c[1])) / den
    L = np.stack([l0, l1, 1 - l0 - l1], -1); k = np.all(L >= -0.02, -1)
    if not k.any(): return None
    return (ys[k] - 0.5).astype(int), (xs[k] - 0.5).astype(int), L[k]

H_, W_ = MASK.shape
ZBUF = {}
for v in ("side", "top", "bottom", "front"):
    zb_ = np.full((H_, W_), -1e9)
    pic, dep = to_pic(v, Vn)
    for t, part in zip(Tri, TPART):
        if part and v in PSPEC[PNAMES[part]].get("unseen", ()): continue      # a piece this view does not draw hides nothing in it
        r = raster(pic[t], W_, H_)
        if r is None: continue
        ys_, xs_, L = r; d = L @ dep[t]; np.maximum.at(zb_, (ys_, xs_), d)
    ZBUF[v] = zb_

# Built pieces over painted skin (Alan, 2026-11-14): where a view's picture shows a horn or blade we built in 3D, that
# view must not paint the skin under it (it would put a flat copy of the blade there). The pieces' own outlines in each
# view, widened by `cut` pixels, mark those spots; skin no view shows gets the body's own scales (body_paint).
PMASK = {}
if spec.get("cut"):
    for v in ("side", "top", "bottom", "front"):
        zp, zs = np.full((H_, W_), -1e9), np.full((H_, W_), -1e9); pic, dep = to_pic(v, Vn)
        for t, part in zip(Tri, TPART):
            r = raster(pic[t], W_, H_)
            if r is not None: np.maximum.at(zp if part else zs, (r[0], r[1]), r[2] @ dep[t])
        m = zp > zs                  # only where the piece is in front of the skin (blades above the head: not from below)
        for _ in range(spec["cut"]): m = m | np.roll(m, 1, 0) | np.roll(m, -1, 0) | np.roll(m, 1, 1) | np.roll(m, -1, 1)
        PMASK[v] = m
    np.save(os.path.join(OUT, "cut.npy"), np.stack([PMASK[v] for v in ("side", "top", "bottom", "front")]))

def sample(pic):
    x = np.clip(pic[:, 0] - 0.5, 0, W_ - 1.001); y = np.clip(pic[:, 1] - 0.5, 0, H_ - 1.001)
    x0, y0 = x.astype(int), y.astype(int); fx, fy = (x - x0)[:, None], (y - y0)[:, None]
    s = SB
    return (s[y0, x0] * (1 - fx) * (1 - fy) + s[y0, x0 + 1] * fx * (1 - fy) + s[y0 + 1, x0] * (1 - fx) * fy + s[y0 + 1, x0 + 1] * fx * fy)

def body_paint(P, under=True):
    """body.colors {scales [r, g, b], under [r, g, b], under_share (0..1 of the height from the bottom), scale (size),
    style ("pointed": layered scales with a point at the back, a light middle line and a little colour change from
    scale to scale; default round), edge ([from, darkness]: the dark line round each scale), plates (optional spacing of
    dark lines across the underside), creases (optional: two lengthwise fold lines on the underside, at this share of
    the half width)}:
    overlapping scales in rows (each covers the front of the one behind, so its back edge shows, with a dark rim), and
    a plain band underneath (jaw, belly) below under_share of the local height (not with under=False: a leg)."""
    C = B["colors"]; x, y, z = P.T; s = C.get("scale", 0.02); pointed = C.get("style") == "pointed"
    top, bot, mid, w = (np.interp(x, X, a) for a in (zt, zb, zm, wt))
    u = x / s; v = np.arctan2(np.abs(y), z - mid) * (w + (top - bot) / 2) / 2 / s     # along, and round from the top
    best_d = np.ones(len(u)); best_cu = np.full(len(u), np.inf); j0 = np.floor(v + 0.5); best_dv = np.ones(len(u)); best_j = j0.copy()
    for dj in (-1, 0, 1):
        j = j0 + dj; off = 0.5 * (j % 2)
        for di in ((-2, -1, 0, 1) if pointed else (-1, 0, 1)):
            cu = np.floor(u - off) + di + 0.5 + off; du, dv = u - cu, v - j
            d = np.where(du >= 0, np.abs(dv) / 1.05 + du / 1.3, np.hypot(du / 0.8, dv / 1.05)) if pointed else np.hypot(du / 0.9, dv / 0.7)
            k = (d < 1) & (cu < best_cu); best_d[k] = d[k]; best_cu[k] = cu[k]; best_dv[k] = dv[k]; best_j[k] = j[k]
    g = np.array(C["scales"]) / 255.0 * ((0.64 + 0.52 * best_d[:, None]) if pointed else (0.7 + 0.5 * (1 - best_d[:, None])))
    if pointed:                       # layered: dark where a scale comes out from under the one in front, light at its point
        g *= (1 + 0.16 * (np.abs(best_dv) < 0.09))[:, None]                                     # the scale's middle line
        g *= (0.9 + 0.2 * np.modf(np.abs(np.sin(best_cu * 12.9898 + best_j * 78.233)) * 43758.5)[0])[:, None]
    e0, e1 = C.get("edge", (0.94, 0.66) if pointed else (0.82, 0.55)); g[best_d > e0] *= e1    # the dark line round each scale
    if not under: return g
    h = (z - bot) / np.maximum(top - bot, 1e-6); sh = C.get("under_share", 0.4)
    g[h < sh] = np.array(C["under"]) / 255.0; g[abs(h - sh) < 0.03] *= 0.6       # the band, with a line on its edge
    if C.get("creases"): g[(h < sh - 0.03) & (np.abs(np.abs(y) / np.maximum(w, 1e-6) - C["creases"]) < 0.03)] *= 0.86   # lengthwise folds
    if C.get("plates"): g[(h < sh - 0.03) & (np.abs((x / C["plates"]) % 1 - 0.5) > 0.465)] *= 0.74   # belly plates
    return g

# Each spot is painted from ONE view (blending many views per texel mixed the mouth into the belly): the view its smooth
# normal faces best, the side preferred until it clearly points up, down or forward (about 60 degrees). Views are only
# cross-faded in a thin BAND where two nearly tie, so the switch is a soft line, not a sawtooth. A view that can't see
# the face (most of 4 inner points behind something nearer than SEE_TOL) is skipped for the whole face.
DIRS = {"side": np.array((0, 1, 0)), "top": np.array((0, 0, 1)), "bottom": np.array((0, 0, -1)), "front": np.array((-1, 0, 0))}
DIRS = {v: DIRS[v] for v in spec.get("paint", DIRS)}             # a view drawn unlike the others can be left out
# Plain-colour pieces, optional "facets" {light [x, y, z] (y = outwards), dark (0..1: how dark a facet turned away gets),
# line (0..1: how dark the lines are), width (texels)}: each facet is tinted by how it faces the light and gets a dark
# line on its creases (edges where the surface turns more than 25 degrees), like the sheets' painted gold plates.
FAC = spec.get("facets"); CREASE = np.zeros((len(Tri), 3), bool); RIDGE = np.zeros((len(Tri), 3), bool)
if FAC:
    FN = np.cross(Vn[Tri[:, 1]] - Vn[Tri[:, 0]], Vn[Tri[:, 2]] - Vn[Tri[:, 0]]); FN /= np.maximum(np.linalg.norm(FN, axis=1, keepdims=True), 1e-12)
    edge = {}
    for fi, t in enumerate(Tri):
        for k in range(3): edge.setdefault(tuple(sorted((int(t[(k + 1) % 3]), int(t[(k + 2) % 3])))), []).append((fi, k))   # the edge facing corner k
    for fs in edge.values():
        hard = len(fs) != 2 or TPART[fs[0][0]] != TPART[fs[1][0]] or FN[fs[0][0]] @ FN[fs[1][0]] < math.cos(math.radians(FAC.get("angle", 25)))
        vex = hard and len(fs) == 2 and (Vn[Tri[fs[1][0]]].mean(0) - Vn[Tri[fs[0][0]]].mean(0)) @ FN[fs[0][0]] < 0    # a raised edge
        for fi, k in fs: CREASE[fi, k] = hard; RIDGE[fi, k] = vex
    FLIGHT = np.array(FAC.get("light", (-0.3, 0.45, 0.84)), float); FLIGHT /= np.linalg.norm(FLIGHT)
BIAS = spec.get("bias", {"side": 0.25}); SEE_TOL = 0.012; BAND = 0.08
HOOK = None
if spec.get("paint_script"):             # a skin's own painter for the body's skin: paint(P, N, colour, ctx) -> colour
    import runpy; HOOK = runpy.run_path(os.path.abspath(spec["paint_script"]))["paint"]
    CTX = dict(sample=sample, to_pic=to_pic, spec=spec, X=X, zt=zt, zb=zb, zm=zm, wt=wt, wb=wb, out=OUT)
INNER = np.array([[4, 1, 1], [1, 4, 1], [1, 1, 4], [2, 2, 2]]) / 6.0
col = np.zeros((TEX, TEX, 3)); done = np.zeros((TEX, TEX), bool)
for fi, t in enumerate(Tri):
    r = raster(np.column_stack([UV[fi][:, 0], 1 - UV[fi][:, 1]]) * TEX, TEX, TEX)   # picture rows run down, UV v runs up
    if r is None: continue
    ys_, xs_, L = r; Pt = Vn[t].copy(); Nt = VN[t].copy(); fn = np.cross(Pt[1] - Pt[0], Pt[2] - Pt[0])
    if not SMOOTH[fi]: Nt[:] = fn / max(np.linalg.norm(fn), 1e-12)          # a flat facet is judged by its own face: at a fin's
                                                                            # edge the corners' blended normals point along the edge
    if Pt[:, 1].mean() < 0: Pt[:, 1] *= -1; Nt[:, 1] *= -1; fn[1] *= -1      # the far side uses the mirror
    nm = PNAMES[TPART[fi]]
    if nm != "body" and PSPEC[nm].get("color"):                                # a measured piece: its own colour
        under = "color_under" in PSPEC[nm] and fn[2] < -0.5 * np.linalg.norm(fn)       # a wing's underside
        c = np.repeat([np.array(PSPEC[nm]["color_under" if under else "color"]) / 255.0], len(L), 0)
        if PSPEC[nm].get("scales"): c = body_paint(L @ Pt, under=False)                         # a leg: the body's own scales
        if PSPEC[nm].get("kind") == "fan":                       # stretched hide: tension ripples fanning out to the edge, fine grain
            a = L @ FAN[Tri[fi]]; tt = a[:, 1]; cc = a[:, 0] / np.maximum(tt, 1e-6); q = np.floor((L @ Pt) / PSPEC[nm].get("grain_size", 0.0035))
            c *= (1 + PSPEC[nm].get("ripple_gain", 0.08) * np.cos(2 * math.pi * PSPEC[nm].get("ripples", 4) * cc) * np.clip(tt * 1.4 - 0.2, 0, 1))[:, None]
            if PSPEC[nm].get("bone_shade"):                    # a soft dark band on the hide beside each bone (bay: a bay's width at the edge; bone_half: a bone's half width at the hub, at the edge)
                bh = PSPEC[nm].get("bone_half", (0.012, 0.005)); dist = np.abs(cc - np.round(cc)) * tt * PSPEC[nm].get("bay", 0.11) - 0.55 * (bh[0] + (bh[1] - bh[0]) * tt)
                c *= (1 - PSPEC[nm]["bone_shade"] * np.exp(-(np.maximum(dist, 0) / PSPEC[nm].get("shade_width", 0.006)) ** 2))[:, None]
            if PSPEC[nm].get("fold_shade"):                    # the two planes of a folded bay: the front half lit, the back half in shade
                c *= (1 + PSPEC[nm]["fold_shade"] * np.where(cc - np.floor(cc) < 0.5, 1.0, -1.0) * np.clip(tt * 2, 0, 1))[:, None]
            if PSPEC[nm].get("crease_shade"):                  # a dark line down the fold in the middle of each bay
                dist = np.abs(cc - np.floor(cc) - 0.5) * tt * PSPEC[nm].get("bay", 0.11)
                c *= (1 - PSPEC[nm]["crease_shade"] * np.exp(-(dist / PSPEC[nm].get("crease_width", 0.003)) ** 2))[:, None]
            c *= (1 + PSPEC[nm].get("grain", 0.06) * (np.modf(np.abs(np.sin(q @ np.array((12.9898, 78.233, 37.719)))) * 43758.5453)[0] * 2 - 1))[:, None]
        for a, b in PSPEC[nm].get("lines", []):                                                # painted lines (leaf veins), top view
            a, b = np.array(a), np.array(b); q = (L @ Pt)[:, :2] - a; t = np.clip(q @ (b - a) / ((b - a) @ (b - a)), 0, 1)
            dist = np.linalg.norm(q - np.outer(t, b - a), axis=1)
            c *= (1 + PSPEC[nm].get("line_gain", 0.3) * np.clip(1 - dist / PSPEC[nm].get("line_width", 0.004), 0, 1))[:, None]
        if PSPEC[nm].get("kind") == "blade":                     # dark lines on its facet edges, like the sheets' plates
            t2 = np.column_stack([UV[fi][:, 0], 1 - UV[fi][:, 1]]) * TEX
            e = np.linalg.norm(t2[[1, 2, 0]] - t2[[2, 0, 1]], axis=1)          # the edge facing each corner
            a2 = abs(np.cross(t2[1] - t2[0], t2[2] - t2[0])); d = (L * (a2 / np.maximum(e, 1e-9))).min(1)
            c *= 0.45 + 0.55 * np.clip((d - 0.5) / 1.5, 0, 1)[:, None]                 # soft-edged, not jagged
        elif FAC and not PSPEC[nm].get("smooth"):                # a smooth piece (a leg pod, a claw) keeps one plain colour
            n = fn / max(np.linalg.norm(fn), 1e-12); dk = np.array(FAC.get("dark", 0.6), float)    # one number, or [r, g, b]
            c *= dk + (1 - dk) * min(max((n @ FLIGHT + 0.25) / 1.1, 0.6 * max(-n[2], 0), 0), 1)     # undersides: bounce light
            t2 = np.column_stack([UV[fi][:, 0], 1 - UV[fi][:, 1]]) * TEX
            e = np.linalg.norm(t2[[1, 2, 0]] - t2[[2, 0, 1]], axis=1); a2 = abs(np.cross(t2[1] - t2[0], t2[2] - t2[0]))
            hl = FAC.get("highlight", 0); dk_edge = CREASE[fi] & ~RIDGE[fi] if hl else CREASE[fi]
            d = np.where(dk_edge, L * (a2 / np.maximum(e, 1e-9)), 1e9).min(1); ln = FAC.get("line", 0.5)
            c *= ln + (1 - ln) * np.clip((d - 0.5) / FAC.get("width", 1.5), 0, 1)[:, None]
            if hl:                                               # a worn, shiny edge where two faces of a plate meet
                d = np.where(RIDGE[fi], L * (a2 / np.maximum(e, 1e-9)), 1e9).min(1)
                c *= 1 + hl * (1 - np.clip((d - 0.5) / FAC.get("width", 1.5), 0, 1))[:, None]
        if HOOK and spec.get("paint_script_all"):                # the skin's painter also gets every plain-colour piece, after its facet shading (grit and shine on plates)
            CTX["piece"] = nm; c = HOOK(L @ Pt, np.repeat([fn / max(np.linalg.norm(fn), 1e-12)], len(L), 0), c, CTX)
        col[ys_, xs_] = c; done[ys_, xs_] = True; continue
    if nm == "body" and "colors" in B and not PMASK:                            # the body's own scales and underside
        col[ys_, xs_] = body_paint(L @ Pt); done[ys_, xs_] = True; continue
    seen, drawn = [], []
    for v in DIRS:
        pic, dep = to_pic(v, INNER @ Pt)
        xi = np.clip(pic[:, 0].astype(int), 0, W_ - 1); yi = np.clip(pic[:, 1].astype(int), 0, H_ - 1)
        if VM[v][yi, xi].sum() < 3: continue          # the view doesn't draw anything there (horns seen from below)
        drawn.append(v)
        if fn @ DIRS[v] > 0 and (dep >= ZBUF[v][yi, xi] - SEE_TOL).sum() >= 3: seen.append(v)
    seen = seen or [max(drawn or DIRS, key=lambda v: fn @ DIRS[v])]
    if nm != "body" and PSPEC[nm].get("paint"):          # a flat piece told its views (a fin: the side; a wing: top and bottom):
        seen = [v for v in PSPEC[nm]["paint"] if fn @ DIRS[v] > 0] or PSPEC[nm]["paint"][:1]   # no part-hidden triangle falls back to a wrong view
    N = L @ Nt; N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9); P = L @ Pt
    pics = {v: to_pic(v, P)[0] for v in seen}
    S = np.stack([N @ DIRS[v] + BIAS.get(v, 0) for v in seen], 1)
    ok = np.ones_like(S, bool)
    if PMASK and nm == "body":                       # a view whose picture shows a built piece there can't paint it
        ok = np.stack([~PMASK[v][np.clip(pics[v][:, 1].astype(int), 0, H_ - 1), np.clip(pics[v][:, 0].astype(int), 0, W_ - 1)]
                       & (N @ DIRS[v] > 0.35) for v in seen], 1)        # and no view at a glancing angle: scales instead
        S = np.where(ok, S, -9.0)
    Wt = np.clip((S - S.max(1, keepdims=True) + BAND) / BAND, 0, 1) * ok
    ws = Wt.sum(1, keepdims=True); c = sum(sample(pics[v]) * Wt[:, k:k + 1] for k, v in enumerate(seen)) / np.maximum(ws, 1e-9)
    bare = ws[:, 0] == 0
    if bare.any(): c[bare] = body_paint(P[bare])            # skin the sheet never shows (under a blade): its own scales
    if HOOK and (nm == "body" or spec.get("paint_script_pieces")): CTX["piece"] = nm; c = HOOK(P, N, c, CTX)
    col[ys_, xs_] = c; done[ys_, xs_] = True
grow(col, done, TEX // 64)                                           # fill gaps and pad islands from their neighbours
col[~done] = col[done].mean(0)

def box(a, r):
    c = np.cumsum(np.cumsum(np.pad(a, ((r + 1, r), (r + 1, r)), mode="edge"), 0), 1)
    return (c[2 * r + 1:, 2 * r + 1:] - c[:-2 * r - 1, 2 * r + 1:] - c[2 * r + 1:, :-2 * r - 1] + c[:-2 * r - 1, :-2 * r - 1]) / (2 * r + 1) ** 2
lum = col @ np.array((0.299, 0.587, 0.114)); height = box(lum, 1) - box(lum, 8)    # lines darker than around = grooves
gy, gx = np.gradient(height); k = spec.get("bump", 8.0)
nrm = np.stack([-gx * k, gy * k, np.ones_like(gx)], -1); nrm /= np.linalg.norm(nrm, axis=-1, keepdims=True)
glow = np.zeros((TEX, TEX))
for r_, g_, b_, tol in spec.get("glow", []):
    glow = np.maximum(glow, np.clip(1 - np.abs(col * 255 - (r_, g_, b_)).sum(-1) / tol, 0, 1))

if spec.get("ao"):                   # crevice shadow, baked: where pieces overlap, tuck under each other or meet the skin
    A = spec["ao"]; s0 = bpy.context.scene; s0.render.engine = "CYCLES"; s0.cycles.device = "CPU"; s0.cycles.samples = A.get("samples", 48)
    aoi = bpy.data.images.new("ao", TEX, TEX, alpha=False, float_buffer=True, is_data=True)
    m0 = bpy.data.materials.new("bake"); m0.use_nodes = True; n0 = m0.node_tree.nodes.new("ShaderNodeTexImage"); n0.image = aoi
    m0.node_tree.nodes.active = n0; ob.data.materials.append(m0)
    if not s0.world: s0.world = bpy.data.worlds.new("bake")
    s0.world.light_settings.distance = A.get("distance", 0.03)
    bpy.ops.object.bake(type="AO", margin=8)
    px = np.empty(TEX * TEX * 4, np.float32); aoi.pixels.foreach_get(px); ao = box(px.reshape(TEX, TEX, 4)[::-1, :, 0].astype(float), 1)
    if A.get("normalize"): ao = np.clip(ao / max(float(np.percentile(ao[done], A["normalize"])), 1e-6), 0, 1)   # open surfaces stay untouched: only what is more hidden than this share of the skin darkens
    ob.data.materials.clear(); print("ao mean", round(float(ao[done].mean()), 3), "darkest 5%", round(float(np.percentile(ao[done], 5)), 3))
    f = 1 - A.get("strength", 0.7) * (1 - np.clip(ao, 0, 1)); tint = np.array(A.get("tint", (0.3, 0.24, 0.18)))
    lit_ = glow[..., None] if spec["ao"].get("spare_glow", True) else 0.0      # a light is not shaded by its own recess (a vent's glowing floor under slats)
    col = col * lit_ + col * (tint + (1 - tint) * f[..., None]) * (1 - lit_)

if spec.get("grade"):                # the finished colour picture, graded as a whole: richer, darker, more contrast
    G = spec["grade"]; lg = (col @ np.array((0.299, 0.587, 0.114)))[..., None]; col = lg + (col - lg) * G.get("saturation", 1.0)
    col = (col - 0.45) * G.get("contrast", 1.0) + 0.45; bk = G.get("black", 0.0); col = np.clip((col - bk) / (1 - bk), 0, 1) * G.get("gain", 1.0)

def save(arr, name, srgb):
    a = np.atleast_3d(arr); a = np.repeat(a, 3, 2) if a.shape[2] == 1 else a
    img = bpy.data.images.new(name, TEX, TEX, alpha=False); img.colorspace_settings.name = "sRGB" if srgb else "Non-Color"
    px = np.concatenate([a[::-1], np.ones((TEX, TEX, 1))], -1).astype(np.float32).ravel(); img.pixels.foreach_set(px)
    img.filepath_raw = os.path.join(OUT, name + ".png"); img.file_format = "PNG"; img.save(); return img
ic = save(col, "skin-color", True); inn = save(nrm * 0.5 + 0.5, "skin-normal", False); ig = save(glow, "skin-glow", False)

mat = bpy.data.materials.new("skin"); mat.use_nodes = True; nt = mat.node_tree; bsdf = nt.nodes["Principled BSDF"]
tc = nt.nodes.new("ShaderNodeTexImage"); tc.image = ic; tn = nt.nodes.new("ShaderNodeTexImage"); tn.image = inn
tg = nt.nodes.new("ShaderNodeTexImage"); tg.image = ig; nm = nt.nodes.new("ShaderNodeNormalMap")
nt.links.new(tc.outputs[0], bsdf.inputs["Base Color"]); nt.links.new(tn.outputs[0], nm.inputs["Color"])
nt.links.new(nm.outputs[0], bsdf.inputs["Normal"]); nt.links.new(tc.outputs[0], bsdf.inputs["Emission Color"])
nt.links.new(tg.outputs[0], bsdf.inputs["Emission Strength"]); bsdf.inputs["Roughness"].default_value = 0.85
if "specular" in spec: bsdf.inputs["Specular IOR Level"].default_value = spec["specular"]     # the default (0.5) mirrors the fill light as a grey veil over dark paint
ob.data.materials.append(mat)

# ---- renders: the four flat views and the three-quarter view, on the sheet's grey
sc = bpy.context.scene; sc.render.engine = "BLENDER_EEVEE"; sc.render.film_transparent = False
sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (*[float((BG ** 2.2).mean())] * 3, 1)   # white fill light as bright as the sheet's grey: a cream belly stays cream
wn = w.node_tree; wn.nodes["Background"].inputs[1].default_value = spec.get("ambient", 1.0)  # fill light on the model
cb = wn.nodes.new("ShaderNodeBackground"); cb.inputs[0].default_value = (*BG ** 2.2, 1)   # what the camera sees behind:
lp = wn.nodes.new("ShaderNodeLightPath"); mx = wn.nodes.new("ShaderNodeMixShader")       # always the sheet's grey
wn.links.new(lp.outputs["Is Camera Ray"], mx.inputs[0]); wn.links.new(wn.nodes["Background"].outputs[0], mx.inputs[1])
wn.links.new(cb.outputs[0], mx.inputs[2]); wn.links.new(mx.outputs[0], wn.nodes["World Output"].inputs[0])
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = spec.get("sun", 1.5)
sun.rotation_euler = (math.radians(35), 0, math.radians(30)); sc.collection.objects.link(sun)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
lo, hi = Vn.min(0), Vn.max(0); ctr = (lo + hi) / 2; size = float(max(hi - lo))
def shoot(name, d, euler=None, ortho=True, res=(1200, 700)):
    """Camera on side d of the model; the flat views are turned like the sheet's (nose left, seen from the left)."""
    d = Vector(d).normalized(); cam.location = Vector(ctr) + d * size * 4
    cam.rotation_euler = euler if euler else (-d).to_track_quat("-Z", "Y").to_euler()
    cam.data.type = "ORTHO" if ortho else "PERSP"; cam.data.ortho_scale = size * 1.15; cam.data.lens = 85
    sc.render.resolution_x, sc.render.resolution_y = res; sc.render.filepath = os.path.join(OUT, "render-%s.png" % name)
    bpy.ops.render.render(write_still=True)
h = math.pi / 2
shoot("side", (0, -1, 0), (h, 0, 0)); shoot("top", (0, 0, 1), (0, 0, 0)); shoot("bottom", (0, 0, -1), (2 * h, 0, 0))
shoot("front", (-1, 0, 0), (h, 0, -h))
yaw, pitch = (math.radians(spec["camera"][k]) for k in ("yaw", "pitch"))
shoot("three_quarter", (-math.sin(yaw) * math.cos(pitch), -math.cos(yaw) * math.cos(pitch), math.sin(pitch)), ortho=False)
shoot("chase", (0.82, -0.3, 0.48), ortho=False)               # behind and above, where the game's camera mostly looks from
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "model.blend"))
print("triangles", len(Tri), "out", OUT)
