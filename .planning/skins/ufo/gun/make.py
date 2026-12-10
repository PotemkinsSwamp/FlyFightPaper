"""The UFO's themed gun: a little ray gun (Alan's yes, 2026-12-09; docs/decisions/2026-12-06-skin-ladder-and-next-skins.md).
Run: blender -b --factory-startup --python-exit-code 1 -P <this file's absolute path>
Writes model.blend (three meshes: light, medium, heavy), ray-color/glow/metal/rough.png and the review renders in
review/. Nothing is uploaded and the UFO's own files are only read.

Shape, one turned (lathe) piece per size, pointing straight ahead (-x) from a gun mark (the socket's mouth centre):
a ball collar the size of the socket (the four sockets face along the swept wing, each at its own angle, so only a
ball fills all four with one model) with a beveled front, three thick rounded discs stepping down, a trumpet into a thin
neck, a ball on the tip. The collar is the same in every size; flange, discs, neck and ball scale with the weapon's
weight. Lengths are on the UFO's ruler (nose to tail = 478)."""
from pathlib import Path
import math
import bpy, bmesh
import numpy as np
from mathutils import Vector

G = Path(__file__).resolve().parent
R08 = G.parent / 'build/r08'
OUT = G / 'review'
OUT.mkdir(exist_ok=True)
K = 478
SEG = 16
COLLAR = 5.4          # the socket's mouth is 5.5 in radius
BACK = -3.2           # the collar ends inside the wing (the socket's floor is 2.5 deep)
SIZES = {'light': .5, 'medium': .75, 'heavy': 1.0}
S, L, B = 'steel', 'light', 'ball'
def disc(x0, thick, rmax, core0, core1, lit, upto=1.0, n=9):
    """A thick disc with a rounded rim: [(ahead, radius, kind)], from the barrel's core up over the rim and back."""
    out = []
    for i in range(n):
        t = i / (n - 1) * upto
        out.append((x0 + thick * t, core0 + (core1 - core0) * t + (rmax - core0 - (core1 - core0) * t) * (1 - abs(2 * t - 1) ** 2.6) ** (1 / 2.6), S))
    if lit:
        out[-1] = out[-1][:2] + (L,)   # the groove after it is green light
    return out


# Ahead of where the barrel leaves the collar, radius, what the stretch after this point is.
BARREL = ([(0, 3.9, S), (.5, 3.6, S), (1.3, 3.6, S), (1.6, 3.3, S), (1.6, 2.5, S)]           # the collar's stepped, beveled boss
          + disc(1.9, 3.4, 5.6, 2.5, 1.5, True) + disc(6.0, 3.0, 4.6, 1.5, 1.5, True)        # lit grooves .7 wide, deep
          + disc(9.7, 2.6, 3.7, 1.5, 1.4, False)                                             # the third, a whole disc
          + [(12.8, 1.4, S), (12.8, 2.6, S), (13.1, 2.75, S),                                # the trumpet's bell
             (14.0, 2.05, S), (15.2, 1.5, S), (16.6, 1.15, S), (18.2, .95, S), (19.8, .95, S)])  # a long flare, a short neck
NECK, TIP, TIP_AT = .95, 2.1, 21.67


def profile(s):
    """[(ahead of the gun mark, radius, kind of the stretch that follows)], back cap first, tip last."""
    join = math.sqrt(COLLAR ** 2 - (4.4 * s) ** 2)
    a0, a1 = math.acos(BACK / COLLAR), math.acos(join / COLLAR)
    pts = [(BACK, 0, S)] + [(COLLAR * math.cos(a), COLLAR * math.sin(a), S) for a in np.linspace(a0, a1, 6)]
    pts += [(join + d * s, r * s, k) for d, r, k in BARREL]
    b0 = math.pi - math.asin(NECK / TIP)
    pts += [(join + (TIP_AT + TIP * math.cos(a)) * s, TIP * math.sin(a) * s, B) for a in np.linspace(b0, 0, 9)]
    return pts


HEAVY = profile(1)
step = [math.dist(a[:2], b[:2]) for a, b in zip(HEAVY, HEAVY[1:])]
V = .02 + .96 * np.concatenate(([0], np.cumsum(step))) / sum(step)   # every size wears the same picture rows


def build(name, s):
    pts = profile(s)
    n = len(pts)
    verts = [(-pts[0][0] / K, 0, 0)]
    for d, r, _ in pts[1:-1]:
        verts += [(-d / K, r * math.cos(2 * math.pi * j / SEG) / K, r * math.sin(2 * math.pi * j / SEG) / K) for j in range(SEG)]
    verts.append((-pts[-1][0] / K, 0, 0))
    ring = lambda i, j: 1 + (i - 1) * SEG + j % SEG
    faces, uvs = [], []
    for j in range(SEG):
        u0, u1 = j / SEG, (j + 1) / SEG
        faces.append((0, ring(1, j), ring(1, j + 1)))
        uvs.append([((u0 + u1) / 2, V[0]), (u0, V[1]), (u1, V[1])])
        for i in range(1, n - 2):
            faces.append((ring(i, j), ring(i + 1, j), ring(i + 1, j + 1))); uvs.append([(u0, V[i]), (u0, V[i + 1]), (u1, V[i + 1])])
            faces.append((ring(i, j), ring(i + 1, j + 1), ring(i, j + 1))); uvs.append([(u0, V[i]), (u1, V[i + 1]), (u1, V[i])])
        faces.append((ring(n - 2, j), len(verts) - 1, ring(n - 2, j + 1))); uvs.append([(u0, V[n - 2]), ((u0 + u1) / 2, V[n - 1]), (u1, V[n - 2])])
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces); me.update()
    me.uv_layers.new().data.foreach_set('uv', np.asarray(uvs, np.float32).ravel())
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    assert all(e.is_manifold and e.is_contiguous for e in bm.edges) and bm.calc_volume(signed=True) > 0
    bm.verts.ensure_lookup_table()
    for f in bm.faces: f.smooth = True
    for i in range(1, n - 1):  # a crisp edge wherever the turned outline has a corner
        a, b, c = (Vector(p[:2]) for p in pts[i - 1:i + 2])
        if (b - a).length > 1e-6 and (c - b).length > 1e-6 and (b - a).angle(c - b) > math.radians(38):
            for j in range(SEG):
                bm.edges.get((bm.verts[ring(i, j)], bm.verts[ring(i, j + 1)])).smooth = False
    bm.to_mesh(me); bm.free()
    assert not me.validate()
    ob = bpy.data.objects.new('UFO ray gun ' + name, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob, len(me.polygons), pts[-1][0]


def paint():
    """The four pictures, painted by row (a row is one place along the gun, the same all the way round)."""
    N = 1024
    v = (np.arange(N) + .5) / N
    k = np.clip(np.searchsorted(V, v) - 1, 0, len(HEAVY) - 2)
    t = np.clip((v - V[k]) / np.maximum(V[k + 1] - V[k], 1e-9), 0, 1)
    P = np.array([p[:2] for p in HEAVY])
    d, r = (P[k, i] * (1 - t) + P[k + 1, i] * t for i in (0, 1))
    kind = np.array([p[2] for p in HEAVY])[k]
    along = np.interp(v, V, np.concatenate(([0], np.cumsum(step))))
    # How deep each row sits between its neighbours: the crevice shadow.
    fine = np.linspace(HEAVY[0][0], HEAVY[-1][0], 2000)
    outer = np.zeros(2000)   # the gun's radius at each place along it (the larger one at a step)
    for a, b in zip(HEAVY, HEAVY[1:]):
        lo, hi = sorted((a[0], b[0]))
        inside = (fine >= lo - 1e-9) & (fine <= hi + 1e-9)
        here = np.full(2000, max(a[1], b[1])) if hi - lo < 1e-9 else a[1] + (b[1] - a[1]) * (fine - a[0]) / (b[0] - a[0])
        outer = np.where(inside, np.maximum(outer, here), outer)
    span = int(1.7 / (fine[1] - fine[0]))
    padded = np.pad(outer, span)
    windows = np.lib.stride_tricks.sliding_window_view(padded, span + 1)
    behind, ahead = windows[:2000].max(1), windows[span:span + 2000].max(1)
    hull = np.interp(d, fine, np.minimum(behind, ahead))   # the lower of the tallest neighbour on each side
    crevice = np.clip((hull - r) / 2.2, 0, 1)
    crevice = np.maximum(crevice, np.clip((.2 - d) / 2.4, 0, 1) * (v < V[7]))   # the collar going into the socket
    lit = kind == L
    edges = np.flatnonzero(np.diff(lit.astype(int)))
    gap = np.min(np.abs(along[:, None] - along[edges][None, :]), 1) if len(edges) else np.full(N, 99.)
    halo = np.where(lit, 0, .8 * np.exp(-gap / .55) + .25 * np.exp(-gap / 1.6))
    seat = np.clip(1 - (along[np.flatnonzero(kind == B)[0]] - along) / 1.3, 0, 1) * (kind == S)  # the tip ball lights its seat
    halo = np.maximum(halo, .3 * seat)
    rng = np.random.default_rng(7)
    def blur(a, sigma, axis):  # wraps round; fine for noise
        f = np.fft.fftfreq(a.shape[axis])
        shape = [1] * a.ndim; shape[axis] = -1
        return np.fft.ifft(np.fft.fft(a, axis=axis) * np.exp(-2 * (math.pi * f * sigma) ** 2).reshape(shape), axis=axis).real
    turned = blur(rng.normal(size=N), 1.1, 0) * .02                                       # lathe rings
    streak = blur(blur(rng.normal(size=(N, N)), .7, 0), 26, 1) * .05                      # fine brushing round it
    u = (np.arange(N) + .5) / N
    sweep = .06 * np.cos(2 * math.pi * (u - .25))[None, :]                                # lighter on top, darker below
    corner = np.zeros(N)
    for i in range(1, len(HEAVY) - 1):  # a worn bright line on every outward corner
        a, b, c = (Vector(p[:2]) for p in HEAVY[i - 1:i + 2])
        if (b - a).length > 1e-6 and (c - b).length > 1e-6 and (b - a).angle(c - b) > math.radians(38) and (b - a).cross(c - b) < 0:
            corner += np.exp(-((v - V[i]) * N / 1.6) ** 2)
    rim = np.clip(1 - crevice * 6, 0, 1)
    value = (1 + turned[:, None] + streak + sweep) * (1 - .5 * crevice[:, None]) + .2 * corner[:, None] + .07 * rim[:, None]
    steel = np.array([0xc2, 0xc2, 0xd0]) * value[:, :, None]
    steel = steel * (1 - .75 * halo[:, None, None]) + halo[:, None, None] * np.array([0x11, 0xee, 0x66]) * .95
    mid = np.zeros(N)
    for a, b in zip(np.r_[0, edges + 1], np.r_[edges + 1, N]):
        if lit[a]:
            mid[a:b] = np.sin(np.linspace(0, math.pi, b - a))
    groove = np.array([0x11, 0xee, 0x66]) + mid[:, None, None] * (np.array([0xcc, 0xff, 0xd6]) - [0x11, 0xee, 0x66]) * .8 + np.zeros((1, N, 1))
    f = np.clip((d - d[kind == B].min()) / (d.max() - d[kind == B].min()), 0, 1)
    ball = np.array([0x16, 0xe2, 0x5c]) + (f ** 1.5)[:, None, None] * (np.array([0xd2, 0xff, 0xdc]) - [0x16, 0xe2, 0x5c]) + np.zeros((1, N, 1))
    color = np.where(lit[:, None, None], groove, np.where((kind == B)[:, None, None], ball, steel)).clip(0, 255)
    glow = np.where(lit, 205 + 50 * mid, np.where(kind == B, 235, 150 * halo))[:, None] + np.zeros((1, N))
    metal = np.where(kind == S, 235, 0)[:, None] + np.zeros((1, N))
    rough = np.where(lit, 62, np.where(kind == B, 36, 46 + 60 * crevice))[:, None] + np.zeros((1, N))
    return {'color': color, 'glow': glow, 'metal': metal, 'rough': rough}


def material(maps):
    mat = bpy.data.materials.new('Ray gun steel'); mat.use_nodes = True
    nt = mat.node_tree; bs = nt.nodes.get('Principled BSDF')
    out = {}
    for y, (name, arr) in enumerate(maps.items()):
        im = bpy.data.images.new('ray-' + name, 1024, 1024, alpha=False)
        a = arr / 255
        if name == 'color':
            a = np.where(a <= .04045, a / 12.92, ((a + .055) / 1.055) ** 2.4)
        else:
            im.colorspace_settings.name = 'Non-Color'
            a = np.repeat(a[:, :, None], 3, 2)
        im.pixels.foreach_set(np.dstack((a, np.ones((1024, 1024)))).astype('f').ravel())
        im.filepath_raw = str(G / ('ray-' + name + '.png')); im.file_format = 'PNG'; im.save(); im.pack(); im.filepath = '//ray-' + name + '.png'
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = im; t.location = (-720, 420 - 300 * y)
        out[name] = t.outputs[0]
    nt.links.new(out['color'], bs.inputs['Base Color']); nt.links.new(out['color'], bs.inputs['Emission Color'])
    nt.links.new(out['metal'], bs.inputs['Metallic']); nt.links.new(out['rough'], bs.inputs['Roughness'])
    gain = nt.nodes.new('ShaderNodeMath'); gain.operation = 'MULTIPLY'; gain.inputs[1].default_value = 2.6; gain.location = (-330, -60)
    nt.links.new(out['glow'], gain.inputs[0]); nt.links.new(gain.outputs[0], bs.inputs['Emission Strength'])
    return mat


bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
mat = material(paint())
facts = {}
for name, s in SIZES.items():
    ob, tris, length = build(name, s)
    ob.data.materials.append(mat)
    facts[name] = (tris, round(length, 2))
print('RAYGUN', facts)
bpy.ops.wm.save_as_mainfile(filepath=str(G / 'model.blend'))

# Review pictures: the saved UFO with its four lenses hidden and a gun at each mark. Never saved over either file.
bpy.ops.wm.open_mainfile(filepath=str(R08 / 'model.blend'))
sc = bpy.context.scene
with bpy.data.libraries.load(str(G / 'model.blend'), link=False) as (src, dst):
    dst.objects = ['UFO ray gun ' + n for n in SIZES]
guns = dict(zip(SIZES, dst.objects))
for o in bpy.data.objects:
    if o.name.startswith('Green lens'):
        o.hide_render = True
marks = [bpy.data.objects['Gun%d' % i].matrix_world.translation.copy() for i in (1, 2, 3, 4)]
placed = []
for m in marks:
    o = guns['heavy'].copy(); sc.collection.objects.link(o); o.location = m; placed.append(o)
cam = sc.camera
sc.cycles.samples = 64; sc.cycles.use_denoising = True


def look(at, to, lens=50, ortho=None):
    cam.location = at; cam.rotation_euler = (Vector(to) - Vector(at)).to_track_quat('-Z', 'Y').to_euler()
    cam.data.type = 'ORTHO' if ortho else 'PERSP'; cam.data.clip_start = .001
    if ortho: cam.data.ortho_scale = ortho
    else: cam.data.lens = lens


def shoot(name, x, y):
    sc.render.resolution_x = x; sc.render.resolution_y = y; sc.render.filepath = str(OUT / (name + '.png'))
    bpy.ops.render.render(write_still=True)


def swap(size, which=(0, 1, 2, 3)):
    for i in which:
        placed[i].data = guns[size].data


m1, m3 = marks[0], marks[2]
mid = (m1 + m3) / 2
look((-.55, -.42, .14), (.48, -.22, .01), 135); shoot('wing', 1200, 520)                 # the round-8 "detail" view
look(mid + Vector((-.36, -.2, .13)), mid + Vector((-.035, 0, -.005)), ortho=.24); shoot('close', 1400, 900)
look(m1 + Vector((-.03, -.3, .035)), m1 + Vector((-.03, 0, 0)), ortho=.115); shoot('side', 1400, 800)
look((-.85, 0, .035), (.49, 0, .014), 50); shoot('front', 1500, 380)
look((2.2, 0, .7), (.5, 0, .04)); shoot('chase', 1280, 720)                              # the game's chase camera
for size in SIZES:  # one size in the same socket, from the same spot
    swap(size)
    look(m1 + Vector((-.2, -.17, .09)), m1 + Vector((-.03, 0, 0)), ortho=.13); shoot('size-' + size, 800, 640)
swap('heavy')
import json
fit = json.loads((R08 / 'spec.json').read_text())['fit']
from mathutils import Matrix
cam.data.type = 'PERSP'; cam.data.lens = 36 * fit['f'] / 1672
mat4 = Matrix(fit['rotation']).to_4x4(); mat4.translation = Vector(fit['at']); cam.matrix_world = mat4
shoot('hero', 1672, 941)                                                                  # the concept picture's own angle
for o in bpy.data.objects:  # one gun by itself, straight from the side, to set beside the reference picture
    if o.type == 'MESH' and o is not placed[0]:
        o.hide_render = True
fill = bpy.data.objects.new('Fill', bpy.data.lights.new('Fill', 'SUN')); sc.collection.objects.link(fill)
fill.data.energy = 1.2; fill.rotation_euler = (math.radians(118), 0, math.radians(-20))  # from below, the camera's side
look(m1 + Vector((-.031, -.3, .0)), m1 + Vector((-.031, 0, 0)), ortho=.085); shoot('alone', 1400, 620)
