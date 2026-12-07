"""Where Graffiti's sprayed words fit on every plane (Alan 2026-12-06: "the words are always on the plane", never split
round the body, "sprayed randomly every time"). Called by rare_sheets.py's graffiti(), which knows the painted letters'
sizes; writes config/graffiti-fit.json (then tools/generate_config.py makes the game's copy).

Step 1, Blender (this file runs itself there when the measurements are missing): the triangles of every body, wing,
nose, tail and booster piece's sheet copy, in template studs -> .planning/skins/tests/faces/tops.json.
Step 2, fit(): every wings + body pair seen from above, in the body's own studs. A wing can sit shifted or resized on its
body (plane_assembly.assemble; a letter at one sheet spot then lands in two places, which read as "Palpper"), so the game
is given each pair's wing shift and works a spot on a wing piece back to where the sheet has it. A word may cross the
body. On a tall body one to three letters sit whole on the body's top and the rest open clear of its sides (`gap`, kept
small: a wide gap reads as two words), so no letter is cut by the body's wall. Each word keeps up to four of its
biggest places per pair; the game takes a new one each time round."""
import json, os, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]; TOPS = ROOT / ".planning/skins/tests/faces/tops.json"
OUT = ROOT / "config/graffiti-fit.json"
sys.path.insert(0, str(Path(__file__).resolve().parent)); import plane_assembly as pa

def dump():
    """In Blender: {model: {piece: [[x, y, z] * 3 per triangle]}} in template studs (as faces.py places them)."""
    import bpy, numpy as np
    models, _ = pa._load(); out = {}
    for mid, (attrs, parts) in models.items():
        if not mid.startswith(("body", "nose", "tail", "wings", "boost")): continue
        for name, pos, size in parts:
            f = pa.PLANES / "skin-sheet" / (name + ".fbx")
            if not f.exists(): continue
            bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=str(f))
            ob = next(o for o in bpy.data.objects if o.type == "MESH"); me = ob.data; M = ob.matrix_world
            raw = np.array([(lambda v: (v.x, v.z, -v.y))(M @ v.co) for v in me.vertices]); lo, hi = raw.min(0), raw.max(0)
            T = np.array(pos) + (raw - (lo + hi) / 2) * np.array(size) / np.maximum(hi - lo, 1e-6)
            tris = [[T[p.vertices[0]], T[p.vertices[i]], T[p.vertices[i + 1]]] for p in me.polygons for i in range(1, len(p.vertices) - 1)]
            out.setdefault(mid, {})[name] = np.round(np.array(tris), 3).reshape(len(tris), 9).tolist()
    TOPS.write_text(json.dumps(out)); print("tops:", len(out), "models")

RES, X0, Z0, NX, NZ = 0.05, -10.0, -11.0, 400, 420                                         # the top-view grid: 0.05 stud a cell
SCALES = [1.0 - 0.05 * i for i in range(11)]                                               # 1.0 .. 0.5 of the letters' full size
TILTS, GAPS, KEEP, ROOM = (-24, -16, -8, -4, 0, 4, 8, 16, 24), (0, .15, .3, .45, .6, .8, 1.0, 1.3, 1.6, 2.0), 4, 1.08

def _mask(tris, up=None, k=1.0, fx=0.0, tx=0.0, fz=0.0, tz=0.0):
    """Top-view cells covered by triangles (template studs, moved to the body's studs); up=True: only up-facing ones (a
    layer's Decal draws on those alone)."""
    import numpy as np
    from PIL import Image, ImageDraw
    im = Image.new("L", (NX, NZ), 0); d = ImageDraw.Draw(im)
    for t in tris:
        p = np.array(t, np.float64).reshape(3, 3); n = np.cross(p[1] - p[0], p[2] - p[0])
        if up and abs(n[1]) < 0.25 * np.linalg.norm(n) + 1e-12: continue                   # a wall; windings are mixed, so the sign is not trusted
        x, z = tx + (p[:, 0] - fx) * k, tz + (p[:, 2] - fz) * k
        d.polygon([((a - X0) / RES, (b - Z0) / RES) for a, b in zip(x, z)], fill=255)
    return np.asarray(im) > 0

def fit(words):
    """words: {word: {"centre": i, "letters": [(dx, dz, w, h), ...]}} at full size, offsets from the centre letter's middle
    (studs, x right, z back). Returns the fits table and writes it."""
    import numpy as np
    from scipy import ndimage
    if not TOPS.exists(): subprocess.run([os.environ.get("BLENDER", "D:/Blender/blender.exe"), "-b", "--factory-startup", "--python", __file__], check=True, stdout=subprocess.DEVNULL)
    tops = json.loads(TOPS.read_text()); models, catalog = pa._load()
    allof = lambda mid: [t for ts in tops[mid].values() for t in ts]
    others = np.zeros((NZ, NX), bool)                                                      # noses and tails: a word keeps to the body and wings
    for mid in tops:
        if mid.startswith(("nose", "tail")): others |= _mask(allof(mid))                    # (boosters hang under the body)
    others = ndimage.binary_dilation(others, iterations=3)
    sx, sz = np.meshgrid(np.linspace(-0.5, 0.5, 6), np.linspace(-0.5, 0.5, 6)); sx, sz = sx.ravel(), sz.ravel()   # sample points across a letter's box
    def cover(mask, x, z, w, h, tilt):
        """The share of each letter's box (middle x, z; w by h; tilted) that lies on the mask. x, z: any shape."""
        c, s = np.cos(np.radians(tilt)), np.sin(np.radians(tilt))
        px, pz = x[..., None] + sx * w * c - sz * h * s, z[..., None] + sx * w * s + sz * h * c
        ix, iz = np.clip(((px - X0) / RES).astype(int), 0, NX - 1), np.clip(((pz - Z0) / RES).astype(int), 0, NZ - 1)
        return mask[iz, ix].mean(-1)
    fits = {}
    for wid in sorted(m for m in tops if m.startswith("wings")):
        for bid in sorted(m for m in tops if m.startswith("body")):
            battrs, wattrs = models[bid][0], models[wid][0]
            bf, bb, wf, wb = (pa._vec(battrs.get(a)) for a in ("WingFront", "WingBack")), None, None, None
            bf, bb = bf; wf, wb = pa._vec(wattrs.get("RootFront")), pa._vec(wattrs.get("RootBack"))
            if bf and bb and wf and wb: k = float(np.linalg.norm(np.subtract(bb, bf)) / np.linalg.norm(np.subtract(wb, wf))); frm, to = wf, bf
            else: k, frm, to = 1.0, (0, 0, 0), (catalog[bid].get("wing_shift") or 0, 0, 0)
            wing = [k, frm[0], to[0], frm[2], to[2]]                                        # body x = to + (sheet x - from) * k, on the right wing
            right = [t for t in allof(wid) if (t[0] + t[3] + t[6]) > 0]
            wr = _mask(right, True, k, frm[0], to[0], frm[2], to[2]); wl = wr[:, ::-1]      # the grid is mirrored about x = 0
            foot = ndimage.binary_dilation(_mask(allof(bid)), iterations=2); top = _mask(allof(bid), True)
            wy = to[1] + (wf[1] - frm[1]) * k if wf else 0.83
            by = max(p[1 + 3 * i] for p in allof(bid) for i in range(3) if frm[2] <= p[2] <= (wb[2] if wb else 4))
            tall = by - wy > 0.65                                                           # the heavy bodies: a wall a letter must not straddle
            seen = ((top | ((wr | wl) & ~foot)) & ~others)
            entry = {"wing": [round(v, 4) for v in wing], "words": {}}
            for word, spec in words.items():
                L = np.array(spec["letters"], np.float64); n, cands = len(L), []
                zs = np.arange(-3.5, 6.01, 0.25)
                # a word laid anywhere (free); on a tall body also: 1 to 3 letters in a row on the body's top, the rest opened clear of its sides
                forms = [(1, n, None, np.array([0.0]))]
                if tall: forms += [(a + 1, b + 1, (L[a, 0] - L[a, 2] / 2 + L[b, 0] + L[b, 2] / 2) / 2, np.array(GAPS)) for a in range(n) for b in range(a, min(a + 3, n))]
                for tilt in TILTS:
                    c, s = np.cos(np.radians(tilt)), np.sin(np.radians(tilt))
                    for first, last, mid, gaps in forms:
                        side = np.array([-1 if i + 1 < first else 1 if i + 1 > last else 0 for i in range(n)]) if mid is not None else np.zeros(n)
                        xs = np.arange(-7, 7.01, 0.25) if mid is None else np.array([0.0])
                        done = np.zeros((len(xs), len(gaps), len(zs)), bool)
                        for sc in SCALES:
                            ok = ~done; x0 = xs if mid is None else np.array([-mid * sc])   # the body's letters sit centred on it
                            for i in range(n):
                                dx = L[i, 0] * sc + side[i] * gaps[None, :, None] + 0 * xs[:, None, None] + 0 * zs[None, None, :]
                                dz = L[i, 1] * sc
                                x = x0[:, None, None] + dx * c - dz * s; z = zs[None, None, :] + dx * s + dz * c
                                w, h = L[i, 2] * sc * ROOM, L[i, 3] * sc * ROOM
                                ok &= cover(seen, x, z, w, h, tilt) >= 0.97
                                if tall:                                                    # a letter is wholly on the body's top or clear of the body
                                    on = cover(foot, x, z, w, h, tilt)
                                    ok &= (on <= 0.02) | ((on >= 0.98) & (cover(top, x, z, w, h, tilt) >= 0.97))
                            for a, b, d in zip(*np.nonzero(ok)): cands.append((sc - 0.25 * float(gaps[b]), sc, float(x0[a]), float(zs[d]), tilt, float(gaps[b]), first, last))
                            done |= ok
                # the biggest and least opened first, then the least tilted; keep places that differ (another spot, row or tilt)
                cands.sort(key=lambda q: (-round(q[0], 3), abs(q[4]), abs(q[2])))
                kept = []
                for q in cands:
                    if kept and q[0] < kept[0][0] - 0.12: break
                    if all(abs(q[2] - o[2]) >= 2.5 or abs(q[3] - o[3]) >= 1.5 or abs(q[4] - o[4]) >= 8 for o in kept): kept.append(q)
                    if len(kept) == KEEP: break
                entry["words"][word] = [[round(q[2], 3), round(q[3], 2), q[4], round(q[1], 2), round(q[5], 2), q[6], q[7]] for q in kept]
                print(wid, bid, "tall" if tall else "low", word, [(round(q[1], 2), q[2], q[3], q[4], q[5], q[6], q[7]) for q in kept])
            fits.setdefault(wid, {})[bid] = entry
    OUT.write_text(json.dumps({"_comment": "Where Graffiti's words fit on each wings + body pair, made by tools/art/graffiti_fit.py (do not edit). "
        "wing: [k, from x, to x, from z, to z], a spot's body x = to + (sheet x - from) * k on the right wing. words: places "
        "[x, z, tilt in degrees, size (1 = full), gap, first, last: the letters before `first` and after `last` move out by `gap` studs] in the body's "
        "studs seen from above; the game takes a new one each time round.", "fits": fits}, indent=1), encoding="utf-8")
    return fits

if __name__ == "__main__":
    try: import bpy
    except ImportError: sys.exit("run through rare_sheets.py graffiti (or in Blender to measure)")
    dump()
