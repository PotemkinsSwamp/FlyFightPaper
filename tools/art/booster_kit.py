"""The workbench the rebuilt boosters share (Balloon Booster first; the Twin Bottle Rockets next): shells with their
places on the picture, one mesh, the unwrap, the one 1024 picture painted in 3D with baked crevice shadows, the Roblox
pieces and the files the concept-to-blender checks read. The method is the Propeller Booster's
(tools/art/propeller_booster.py), which keeps its own copy.
# ponytail: the propeller predates this file and is uploaded; fold it in here only if it is ever rebuilt.

Model frame: x from the front backwards, y across, z up; 1 unit = the booster's whole length on its sheet (`L` px).
A build script makes a Booster, adds shells part by part, then calls finish(), paint(), bake(), picture(), roblox()
and checks() in that order.
"""
import bpy, bmesh, json, math, os, shutil
import numpy as np
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__)); SKIN_SHEETS = os.path.join(HERE, "../../assets/models/planes/skin-sheet")
FBX = dict(use_selection=True, object_types={"MESH"}, global_scale=.01, apply_unit_scale=False, apply_scale_options="FBX_SCALE_NONE",
           axis_forward="-Z", axis_up="Y", bake_space_transform=True, use_mesh_modifiers=True, use_triangles=True,
           mesh_smooth_type="FACE", add_leaf_bones=False, bake_anim=False, path_mode="STRIP", embed_textures=False)


def frames(path):
    """Parallel-transport frames along a 3D polyline: tangent, normal, binormal at each point."""
    P = [Vector(p) for p in path]; T = []
    for i in range(len(P)):
        a, b = P[max(i - 1, 0)], P[min(i + 1, len(P) - 1)]; T.append((b - a).normalized())
    n = T[0].cross(Vector((0, 0, 1))) if abs(T[0].z) < 0.9 else T[0].cross(Vector((1, 0, 0)))
    n = T[0].cross(n).normalized(); N = []
    for i, t in enumerate(T):
        if i: n = (n - t * n.dot(t)).normalized()
        N.append(n.copy())
    return P, T, N, [t.cross(n) for t, n in zip(T, N)]


def catmull(points, n):
    """A smooth open curve through the points, n samples per span."""
    P = [np.array(p, float) for p in points]; out = []
    for i in range(len(P) - 1):
        a, b, c, d = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
        for t in np.linspace(0, 1, n, endpoint=False):
            out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    out.append(P[-1]); return out


def raster(tri2, W, H):
    """Pixels inside triangle tri2 (3, 2) on a W x H grid: (ys, xs, barycentric (n, 3))."""
    x0, y0 = np.maximum(np.floor(tri2.min(0) - 1).astype(int), 0); x1, y1 = np.minimum(np.ceil(tri2.max(0) + 1).astype(int), (W, H))
    if x1 <= x0 or y1 <= y0: return None
    xs, ys = np.meshgrid(np.arange(x0, x1) + 0.5, np.arange(y0, y1) + 0.5)
    a, b, c = tri2; den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
    if abs(den) < 1e-12: return None
    l0 = ((b[1] - c[1]) * (xs - c[0]) + (c[0] - b[0]) * (ys - c[1])) / den
    l1 = ((c[1] - a[1]) * (xs - c[0]) + (a[0] - c[0]) * (ys - c[1])) / den
    h = abs(den) / np.maximum(np.linalg.norm(tri2[[1, 2, 0]] - tri2[[2, 0, 1]], axis=1), 1e-9)   # each corner's height, in pixels
    Lb = np.stack([l0, l1, 1 - l0 - l1], -1); k = np.all(Lb >= -0.75 / h, -1)   # under a pixel past its edges: nothing lands on a neighbour island
    if not k.any(): return None
    return (ys[k] - 0.5).astype(int), (xs[k] - 0.5).astype(int), Lb[k]


def grow(img, done, steps):
    """Spread colours from the done pixels into their empty neighbours, one pixel per step (in place)."""
    for _ in range(steps):
        acc = np.zeros_like(img); cnt = np.zeros(done.shape)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            sd = np.roll(done, (dy, dx), (0, 1)); acc += np.roll(img, (dy, dx), (0, 1)) * sd[..., None]; cnt += sd
        g = (~done) & (cnt > 0); img[g] = acc[g] / cnt[g, None]; done |= g


class Booster:
    def __init__(self, name, parts, map_ids, L, only=None, tex=1024):
        """parts: names, the body first (the checks keep part 0 in every close-up); map_ids: {part: its piece-map number}."""
        self.name, self.parts, self.map, self.L, self.only, self.tex = name, parts, map_ids, float(L), only, tex
        self.bm = bmesh.new(); self.uvl = self.bm.loops.layers.uv.new("uv")
        self.auto = self.bm.faces.layers.int.new("auto"); self.var = self.bm.faces.layers.int.new("variant")
        self.variant = 0                                        # shells added now belong to this variant (0: always on the model)

    def want(self, name): return name == self.parts[0] or self.only is None or self.map[name] in self.only

    # ------------------------------------------------------------------------------------------------ shells
    def shell(self, verts, faces, name, uvs=None):
        """A closed shell (its own vertices) whose faces belong to part `name`. `uvs`: for each face, its corners'
        places on the picture in model units (islands are packed later); without, Blender unwraps the shell."""
        vs = [self.bm.verts.new(v) for v in verts]
        for i, f in enumerate(faces):
            face = self.bm.faces.new([vs[j] for j in f]); face.material_index = self.parts.index(name); face[self.var] = self.variant; face[self.auto] = not uvs
            if uvs:
                for loop, q in zip(face.loops, uvs[i]): loop[self.uvl].uv = q

    def loft(self, rings, name):
        """A closed skin through rings of equal point count (flat caps at both ends), unrolled on the picture: its
        length along, each ring's points evenly across."""
        n = len(rings[0]); R = [[Vector(p) for p in r] for r in rings]; verts = [p for r in R for p in r]
        mid = [sum(r, Vector()) / n for r in R]; s = [0.0]
        for a, b in zip(R, R[1:]): s.append(s[-1] + sum((q - p).length for p, q in zip(a, b)) / n)   # a flat ring between two rings still gets its width
        c = max(sum((r[k] - r[k - 1]).length for k in range(n)) for r in R) / n
        faces, uvs = [], []
        for i in range(len(R) - 1):
            for k in range(n):
                j = (k + 1) % n; faces.append((i * n + k, i * n + j, (i + 1) * n + j, (i + 1) * n + k))
                uvs.append(((s[i], k * c), (s[i], (k + 1) * c), (s[i + 1], (k + 1) * c), (s[i + 1], k * c)))
        def cap(r, m, off):                                         # a ring laid flat in its own plane
            e1 = (r[0] - m).normalized(); e2 = e1.cross(r[1] - m).normalized().cross(e1)
            return [(off + (p - m).dot(e1), -1 + (p - m).dot(e2)) for p in r]
        faces.append(tuple(range(n - 1, -1, -1))); last = (len(R) - 1) * n; faces.append(tuple(last + k for k in range(n)))
        uvs.append(cap(R[0], mid[0], -1)[::-1]); uvs.append(cap(R[-1], mid[-1], -2))
        self.shell(verts, faces, name, uvs)

    def tube(self, path, radius, sides, name):
        """A round tube along `path` (one radius, or one per point), closed with flat caps."""
        P, T, N, B = frames(path); R = radius if isinstance(radius, (list, tuple)) else [radius] * len(P)
        self.loft([[p + (n * math.cos(2 * math.pi * k / sides) + b * math.sin(2 * math.pi * k / sides)) * r for k in range(sides)] for p, n, b, r in zip(P, N, B, R)], name)

    def strip(self, path, half_w, half_t, name, across=False):
        """A flat strip (rectangular section, `half_w` wide, `half_t` thick) along a path; sharp folds keep their
        thickness (mitred). The path lies in the x-z plane and the strip is wide in y; `across`: the path lies in the
        y-z plane and the strip is wide in x."""
        P = [Vector(p) for p in path]; verts = []; s = [0.0]
        W = Vector((1, 0, 0)) if across else Vector((0, 1, 0))
        for a, b in zip(P, P[1:]): s.append(s[-1] + (b - a).length)
        ring = [(-w, w, w + 2 * t, 3 * w + 2 * t, 3 * w + 4 * t) for w, t in zip(half_w, half_t)]   # round the section, unrolled
        for i, p in enumerate(P):
            d0 = (p - P[i - 1]).normalized() if i else None; d1 = (P[i + 1] - p).normalized() if i < len(P) - 1 else None
            t = ((d0 or d1) + (d1 or d0)).normalized(); n = W.cross(t).normalized()             # in the path's plane, square to the path
            miter = 1.0 / max(0.3, n.dot(W.cross(d0 or d1).normalized()))
            for sy, sn in ((-1, -1), (1, -1), (1, 1), (-1, 1)): verts.append(p + W * sy * half_w[i] + n * sn * half_t[i] * miter)
        faces, uvs = [], []
        for i in range(len(P) - 1):
            for k in range(4):
                j = (k + 1) % 4; faces.append((i * 4 + k, i * 4 + j, (i + 1) * 4 + j, (i + 1) * 4 + k))
                uvs.append(((s[i], ring[i][k]), (s[i], ring[i][k + 1]), (s[i + 1], ring[i + 1][k + 1]), (s[i + 1], ring[i + 1][k])))
        cap = lambda i, off: [(off, 0), (off + 2 * half_w[i], 0), (off + 2 * half_w[i], 2 * half_t[i]), (off, 2 * half_t[i])]
        faces.append((3, 2, 1, 0)); e = (len(P) - 1) * 4; faces.append((e, e + 1, e + 2, e + 3))
        uvs.append(cap(0, -1)[::-1]); uvs.append(cap(-1, -2))
        self.shell(verts, faces, name, uvs)

    # ---------------------------------------------------------------------------------- one mesh and its unwrap
    def finish(self, shrink=None):
        """One mesh object, unwrapped and packed. `shrink`: {variant: factor} gives a variant less of the picture."""
        bm = self.bm; bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bmesh.ops.triangulate(bm, faces=bm.faces); bm.faces.ensure_lookup_table()
        auto = np.array([f[self.auto] for f in bm.faces], bool); self.variants = np.array([f[self.var] for f in bm.faces])
        me = self.me = bpy.data.meshes.new(self.name); bm.to_mesh(me); bm.free()
        for p in me.polygons: p.use_smooth = True
        self.PART = np.array([p.material_index for p in me.polygons])
        for o in list(bpy.data.objects): bpy.data.objects.remove(o)
        ob = self.ob = bpy.data.objects.new(self.name, me); bpy.context.scene.collection.objects.link(ob)
        bpy.context.view_layer.objects.active = ob; ob.select_set(True)
        if auto.any():
            bpy.ops.object.mode_set(mode="EDIT"); bpy.context.tool_settings.mesh_select_mode = (False, False, True)
            eb = bmesh.from_edit_mesh(me); eb.faces.ensure_lookup_table()
            for f in eb.faces: f.select_set(bool(auto[f.index]))
            eb.select_flush_mode(); bmesh.update_edit_mesh(me)
            bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.0, area_weight=0.0, correct_aspect=True); bpy.ops.object.mode_set(mode="OBJECT")
        bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.select_all(action="SELECT"); bpy.ops.uv.average_islands_scale()
        bpy.ops.object.mode_set(mode="OBJECT"); uvl = me.uv_layers.active.data
        for poly in me.polygons:
            k = (shrink or {}).get(int(self.variants[poly.index]))
            if k:
                for li in poly.loop_indices: uvl[li].uv = uvl[li].uv * k
        bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.select_all(action="SELECT")
        bpy.ops.uv.pack_islands(margin=0.006, rotate=True); bpy.ops.object.mode_set(mode="OBJECT")
        self.V = np.array([v.co[:] for v in me.vertices]); self.T = np.array([p.vertices[:] for p in me.polygons])
        self.UV = np.array([[me.uv_layers.active.data[li].uv[:] for li in p.loop_indices] for p in me.polygons])
        V, T = self.V, self.T; FN = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]])
        self.FN = FN / np.maximum(np.linalg.norm(FN, axis=1, keepdims=True), 1e-12)

    # ------------------------------------------------------------------------------------------------ the picture
    def paint(self, base, colour, lined=(), line=None, soft=0.01, skip_edge=None):
        """The picture, painted where each triangle lies on it. base: {part: (r, g, b) 0-255}. colour(part, face, P, c)
        -> c shades the points P (n, 3) of one triangle. Parts in `lined` get soft edge shading: `line`'s colour factor
        (default 0.7) right at every edge and fold sharper than 35 degrees, gone `soft` model units in (no hard outlines:
        Alan 2026-12-06). skip_edge(part, normal a, normal b) -> True leaves that edge unshaded."""
        V, T, FN, PART, TEX = self.V, self.T, self.FN, self.PART, self.tex; line = line or {}
        edge = {}
        for fi, t in enumerate(T):
            for k in range(3): edge.setdefault(tuple(sorted((int(t[(k + 1) % 3]), int(t[(k + 2) % 3])))), []).append(fi)
        segs = {self.parts.index(nm): [] for nm in lined}
        for (v0, v1), fs in edge.items():
            if len(fs) != 2 or PART[fs[0]] not in segs or FN[fs[0]] @ FN[fs[1]] > math.cos(math.radians(35)): continue
            if skip_edge and skip_edge(self.parts[PART[fs[0]]], FN[fs[0]], FN[fs[1]]): continue
            segs[PART[fs[0]]].append((V[v0], V[v1]))
        segs = {k: (np.array([a for a, _ in v]), np.array([b for _, b in v])) for k, v in segs.items() if v}
        def edge_distance(P, part):
            A, B = segs[part]; AB = B - A; t = np.clip(((P[:, None] - A) * AB).sum(-1) / (AB * AB).sum(-1), 0, 1)
            return np.linalg.norm(P[:, None] - (A + t[..., None] * AB), axis=-1).min(1)
        hits = np.zeros((TEX, TEX), int); col = np.zeros((TEX, TEX, 3)); done = np.zeros((TEX, TEX), bool)
        own = np.zeros((TEX, TEX), int); prt = np.zeros((TEX, TEX), int)
        for fi, t in enumerate(T):
            r = raster(np.column_stack([self.UV[fi][:, 0], 1 - self.UV[fi][:, 1]]) * TEX, TEX, TEX)   # picture rows run down, UV v runs up
            if r is None: continue
            ys, xs, Lb = r; P = Lb @ V[t]; nm = self.parts[PART[fi]]
            c = colour(nm, fi, P, np.repeat([np.array(base[nm]) / 255.0], len(Lb), 0))
            if PART[fi] in segs:
                ln = np.array(line.get(nm, (0.7, 0.7, 0.7))); c = c * (ln + (1 - ln) * np.clip(edge_distance(P, PART[fi]) / soft, 0, 1)[:, None])
            col[ys, xs] = c; done[ys, xs] = True; own[ys, xs] = self.variants[fi]; prt[ys, xs] = PART[fi]
            inside = (Lb > 0.05).all(1); hits[ys[inside], xs[inside]] += 1
        print("picture used", round(float(done.mean()) * 100), "%; spots two triangles share:", int((hits > 1).sum()), "(0: no island lies over another)")
        self.col, self.done, self.own, self.prt = col, done, own, prt

    def bake(self, groups, distance, strength=0.7, tint=(0.3, 0.24, 0.18), grey=()):
        """Crevice shadows baked into the picture: how hidden each spot is from open sky within `distance` model units.
        groups: lists of variants baked together, e.g. [(0, 1), (2,)]: each variant's pixels take the bake of its own
        group, made without the other variants (they lie through each other). `strength`: one number or {part: number}.
        Shadows are tinted warm; parts in `grey` (the game tints them) get grey ones."""
        sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.device = "CPU"; sc.cycles.samples = 64; TEX = self.tex
        sc.world = bpy.data.worlds.new("w"); sc.world.light_settings.distance = distance
        ao = np.ones((TEX, TEX)); self.ob.hide_render = True
        for g in groups:
            o = self.ob.copy(); o.data = self.me.copy(); sc.collection.objects.link(o); o.hide_render = False
            b2 = bmesh.new(); b2.from_mesh(o.data); b2.faces.ensure_lookup_table()
            bmesh.ops.delete(b2, geom=[f for f in b2.faces if self.variants[f.index] not in (0,) + tuple(g)], context="FACES"); b2.to_mesh(o.data); b2.free()
            img = bpy.data.images.new("ao", TEX, TEX, alpha=False, float_buffer=True, is_data=True)
            m0 = bpy.data.materials.new("bake"); m0.use_nodes = True; n0 = m0.node_tree.nodes.new("ShaderNodeTexImage"); n0.image = img
            m0.node_tree.nodes.active = n0; o.data.materials.append(m0)
            for p in o.data.polygons: p.material_index = 0; p.use_smooth = False   # flat: smoothed corners tilt a big flat face's shadows into wedges
            for other in bpy.data.objects: other.select_set(other is o)
            bpy.context.view_layer.objects.active = o; bpy.ops.object.bake(type="AO", margin=3)   # 3 px past each island, or unbaked rim pixels show as dark dashes on every seam
            px = np.empty(TEX * TEX * 4, np.float32); img.pixels.foreach_get(px); got = px.reshape(TEX, TEX, 4)[::-1, :, 0].astype(float)
            pick = np.isin(self.own, g); ao[pick] = got[pick]; bpy.data.objects.remove(o); bpy.data.images.remove(img)
        self.ob.hide_render = False
        for i in range(len(self.parts)):                            # per part, its open surfaces stay untouched: only what is more hidden darkens
            m = self.done & (self.prt == i)
            if m.any(): ao[m] = np.clip(ao[m] / max(float(np.percentile(ao[m], 85)), 1e-6), 0, 1)
        k = np.array([strength.get(nm, 0.7) if isinstance(strength, dict) else strength for nm in self.parts])[self.prt]
        shade = (1 - k * (1 - np.clip(ao, 0, 1)))[..., None]
        t = np.where(np.isin(self.prt, [self.parts.index(n) for n in grey])[..., None], (0.25, 0.25, 0.25), tint)
        self.col = self.col * (t + (1 - t) * shade)
        print("crevice shadows: mean", round(float(ao[self.done].mean()), 3), "darkest 5%", round(float(np.percentile(ao[self.done], 5)), 3))

    def picture(self, path, team=(), team_colour=(92, 152, 236)):
        """Saves the picture and puts two materials on the mesh: plain, and tinted `team_colour` for the `team` parts
        (the game tints them to the team colour; the renders here use the sheet's blue)."""
        col, done, TEX = self.col, self.done.copy(), self.tex; grow(col, done, 8); col[~done] = col[self.done].mean(0)
        pic = self.pic = bpy.data.images.new(self.name + "-color", TEX, TEX, alpha=False); pic.colorspace_settings.name = "sRGB"
        pic.pixels.foreach_set(np.concatenate([np.clip(col, 0, 1)[::-1], np.ones((TEX, TEX, 1))], -1).astype(np.float32).ravel())
        pic.filepath_raw = path; pic.file_format = "PNG"; pic.save(); self.pic_path = path; self.team = [self.parts.index(n) for n in team]
        for nm in ("paint", "paint-team"):
            m = bpy.data.materials.new(nm); m.use_nodes = True; nt = m.node_tree; bsdf = nt.nodes["Principled BSDF"]
            tx = nt.nodes.new("ShaderNodeTexImage"); tx.image = pic; out = tx.outputs[0]
            if nm == "paint-team":
                mx = nt.nodes.new("ShaderNodeMix"); mx.data_type = "RGBA"; mx.blend_type = "MULTIPLY"; mx.inputs[0].default_value = 1.0
                nt.links.new(out, mx.inputs[6]); mx.inputs[7].default_value = (*[(v / 255) ** 2.2 for v in team_colour], 1); out = mx.outputs[2]
            nt.links.new(out, bsdf.inputs["Base Color"]); bsdf.inputs["Roughness"].default_value = 0.7; self.me.materials.append(m)

    # ------------------------------------------------------------------------------------------- the Roblox pieces
    def roblox(self, folder, cid, studs, cuts, meta, script):
        """The model cut into the pieces the game moves or tints apart, each an FBX centred on its own box in Roblox's
        axes like every plane piece, all wearing color.png. folder/pieces.json says where each sits in the booster's
        own frame (studs before the body's scale; x right, y up, z back; origin the model's). cuts: (name, face mask,
        half (1 left, -1 right, 0 whole), attributes, wears a skin's pattern: True, "wrap" for a round piece, or "wrap-ends"
        for a round piece whose end faces are wrapped too (the bottles' caps: a flat-laid end showed as a dot of another colour)). Once booster_preview.py has measured the
        spots, a second run also writes the printed-sheet skin copies into planes/skin-sheet/."""
        folder = os.path.abspath(folder); os.makedirs(folder, exist_ok=True)
        old = os.path.join(folder, "pieces.json"); spots = json.load(open(old)).get("spots") if os.path.exists(old) else None
        layout = json.load(open(os.path.join(SKIN_SHEETS, "layout.json")))
        def sheet_uv(p, n):
            """Where a point of the plane (studs before scale) lies on a printed skin sheet, as skin_sheet.py lays it."""
            lo, hi, k = layout["bounds"]["min"], layout["bounds"]["max"], layout["k"]; axis = (1, 0, 2)[int(np.argmax(np.abs(n[[1, 0, 2]])))]
            x, y, w, h = layout["regions"][("SIDE", "TOP", "FRONT")[axis]]["rect_pixels"]
            px, py = ((x + k * (p[0] - lo[0]), y + k * (p[2] - lo[2])) if axis == 1 else (x + k * (p[1] - lo[1]), y + k * (p[2] - lo[2])) if axis == 0
                      else (x + k * (p[0] - lo[0]), y + k * (hi[1] - p[1])))
            assert 0 <= px <= 1024 and 0 <= py <= 1024, ("off the skin sheet", p); return px / 1024, 1 - py / 1024
        rows, wrap_r = [], None
        for name, keep, cut, attrs, skin in cuts:
            b2 = bmesh.new(); b2.from_mesh(self.me); b2.faces.ensure_lookup_table()
            bmesh.ops.delete(b2, geom=[f for f in b2.faces if not keep[f.index]], context="FACES")
            if cut: bmesh.ops.bisect_plane(b2, geom=b2.verts[:] + b2.edges[:] + b2.faces[:], plane_co=(0, 0, 0), plane_no=(0, cut, 0), clear_outer=True)
            for v in b2.verts: v.co = Vector((v.co.y, -v.co.x, v.co.z)) * studs   # Blender's plane frame: x right, y to the nose, z up
            lo = Vector([min(v.co[i] for v in b2.verts) for i in range(3)]); hi = Vector([max(v.co[i] for v in b2.verts) for i in range(3)]); c = (lo + hi) / 2
            for v in b2.verts: v.co -= c
            centre, size = [round(c.x, 4), round(c.z, 4), round(-c.y, 4)], [round(hi.x - lo.x, 4), round(hi.z - lo.z, 4), round(hi.y - lo.y, 4)]
            for copy in ([False, True] if skin and spots else [False]):
                if copy:                                            # the skin copy: the same shape, laid on the sheet where it sits on the standard body
                    at = np.array(spots["body_standard"]) + centre; uvl2 = b2.loops.layers.uv.active; b2.normal_update()
                    plane = lambda v: at + (v.co.x, v.co.z, -v.co.y)
                    if skin in ("wrap", "wrap-ends"):               # a round piece: its middle line, from its points' middles in twelve slices along the plane
                        pts = np.array([plane(v) for v in b2.verts]); edge = np.linspace(pts[:, 2].min(), pts[:, 2].max(), 13)
                        mid = np.array([pts[s].mean(axis=0) for s in ((pts[:, 2] >= a) & (pts[:, 2] <= b) for a, b in zip(edge, edge[1:])) if s.any()])
                        middle = lambda p: (np.interp(p[2], mid[:, 2], mid[:, 0]), np.interp(p[2], mid[:, 2], mid[:, 1]))
                        wrap_r = wrap_r or max(math.hypot(p[0] - middle(p)[0], p[1] - middle(p)[1]) for p in pts)   # the first round piece's: the pattern runs on from piece to piece
                    for f in b2.faces:
                        n = np.array((f.normal.x, f.normal.z, -f.normal.y)); ps = [plane(l.vert) for l in f.loops]
                        if skin == "wrap-ends" or skin == "wrap" and abs(n[2]) < 0.98:     # the sheet's top view wrapped round the piece from its underside (the seam on top, under the
                            turn = [math.atan2(p[0] - middle(p)[0], middle(p)[1] - p[1]) for p in ps]   # straw): choosing a view face by face cut steps across the curve
                            if max(turn) - min(turn) > math.pi: turn = [t + 2 * math.pi if t < 0 else t for t in turn]
                            ps, n = [(wrap_r * t, 0, p[2]) for t, p in zip(turn, ps)], np.array((0, 1, 0))
                        for l, p in zip(f.loops, ps): l[uvl2].uv = sheet_uv(p, n)
                m2 = bpy.data.meshes.new(name); b2.to_mesh(m2); o = bpy.data.objects.new("%s-%s" % (cid, name), m2); bpy.context.scene.collection.objects.link(o)
                for p in m2.polygons: p.use_smooth = True
                o.modifiers.new("split", "EDGE_SPLIT").split_angle = math.radians(40)
                for other in bpy.data.objects: other.select_set(other is o)
                bpy.context.view_layer.objects.active = o
                bpy.ops.export_scene.fbx(filepath=os.path.join(SKIN_SHEETS if copy else folder, o.name + ".fbx"), **FBX); tris = sum(len(p.vertices) - 2 for p in m2.polygons)
                bpy.data.objects.remove(o)
            rows.append(dict(piece="%s-%s" % (cid, name), centre=centre, size=size, triangles=tris, skin=bool(skin), **attrs)); b2.free()
        shutil.copyfile(self.pic_path, os.path.join(folder, "color.png"))
        json.dump(dict(booster=cid, from_=script, studs_per_unit=studs, picture="color.png", **meta, pieces=rows, **({"spots": spots} if spots else {})), open(old, "w"), indent=1)
        print("ROBLOX pieces:", {r["piece"]: r["triangles"] for r in rows}, "skin copies written" if spots else "no skin copies yet (run booster_preview.py spots first)")

    # ------------------------------------------------------------------------------------------ the checks' files
    def checks(self, out, keep):
        """mesh.npz and model.blend for sheet_tools.py numbers and match_views.py (only the faces in `keep`: one
        variant on the model), and flat renders from the side, the top and the back."""
        me, ob = self.me, self.ob; b2 = bmesh.new(); b2.from_mesh(me); b2.faces.ensure_lookup_table(); tag = b2.faces.layers.int.new("part")
        for f in b2.faces: f[tag] = int(self.PART[f.index])
        bmesh.ops.delete(b2, geom=[f for f in b2.faces if not keep[f.index]], context="FACES"); b2.faces.ensure_lookup_table()
        PART = np.array([f[tag] for f in b2.faces]); b2.to_mesh(me); b2.free()
        for p, k in zip(me.polygons, PART): p.material_index = int(k in self.team); p.use_smooth = True
        ob.modifiers.new("split", "EDGE_SPLIT").split_angle = math.radians(40)
        V = np.array([v.co[:] for v in me.vertices]); T = np.array([p.vertices[:] for p in me.polygons])
        np.savez(os.path.join(out, "mesh.npz"), V=V, T=T, part=PART, names=np.array(self.parts), map=np.array([self.map[n] for n in self.parts]))
        sc = bpy.context.scene; sc.render.engine = "BLENDER_EEVEE"; sc.render.film_transparent = False; sc.view_settings.view_transform = "Standard"
        w = sc.world or bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.75, 0.75, 0.75, 1)
        sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sun.data.energy = 2.0
        sun.data.use_shadow = False                                 # the sheets are lit evenly: shadows would hide shape
        sun.rotation_euler = (math.radians(35), 0, math.radians(30)); sc.collection.objects.link(sun)
        cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
        lo, hi = V.min(0), V.max(0); ctr = (lo + hi) / 2; size = float(max(hi - lo)); h = math.pi / 2
        for name, d, euler in (("side", (0, -1, 0), (h, 0, 0)), ("top", (0, 0, 1), (0, 0, 0)), ("back", (1, 0, 0), (h, 0, h))):
            cam.location = Vector(ctr) + Vector(d) * size * 4; cam.rotation_euler = euler; cam.data.type = "ORTHO"; cam.data.ortho_scale = size * 1.15
            sc.render.resolution_x, sc.render.resolution_y = 1200, 700; sc.render.filepath = os.path.join(out, "render-%s.png" % name); bpy.ops.render.render(write_still=True)
        bpy.context.preferences.filepaths.save_version = 0         # no model.blend1 beside it
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, "model.blend"))
        print("triangles", len(T), "by part", {nm: int((PART == i).sum()) for i, nm in enumerate(self.parts)})
