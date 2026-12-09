"""Mythical trail choreography and a measured close chase for trail_preview.py."""
import math
import random
import subprocess
import tempfile
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector

import trail_pieces
import trail_pixel

Z = Vector((0, 0, 1))


def smooth(x):
    x = min(1, max(0, x))
    return x*x*(3-2*x)


def mix(a, b, k):
    return a + (b-a)*k


def approach(eye, mid, target, close, zoom):
    # Logarithmic distance keeps a move into a small detail from accelerating at the end.
    offset = eye-mid
    mid = mix(mid, target, zoom)
    radius = offset.length**(1-zoom)*close.length**zoom
    return mid + offset.normalized().slerp(close.normalized(), zoom)*radius, mid


def load_skin(root, rig, length, spec):
    folder = root / ".planning/skins" / spec["preview_skin"]
    with bpy.data.libraries.load(str(folder / "build" / spec["mythical_round"] / "model.blend")) as (src, dst):
        dst.objects = src.objects
    models = [o for o in dst.objects if o.type == "MESH" and not o.hide_render]
    markers = [o for o in dst.objects if o.name.startswith("Float")]
    for old in list(rig.children):
        bpy.data.objects.remove(old, do_unlink=True)
    transforms = [(o, o.matrix_world.copy()) for o in models]
    xs = [(mat @ Vector(c)).x for o, mat in transforms for c in o.bound_box]
    scale = length / (max(xs)-min(xs))
    centre = (min(xs)+max(xs))/2
    if markers:
        with bpy.data.libraries.load(str(folder / "floaters" / spec["floater"])) as (src, dst):
            dst.objects = src.objects
        stone, = [o for o in dst.objects if o.type == "MESH"]
        assert len(markers) == spec["count"]
        for marker in markers:
            transforms.append((stone.copy(), marker.matrix_basis @ Matrix.Scale(marker.get("PreviewLength", 1), 4)))
    fit = Matrix.Scale(scale, 4) @ Matrix.Rotation(-math.pi/2, 4, 'Z') @ Matrix.Translation((-centre, 0, 0))
    for ob, mat in transforms:
        bpy.context.scene.collection.objects.link(ob)
        ob.parent = rig
        ob.matrix_basis = fit @ mat
    x, z = spec["outlet"]
    print("Skin", spec["preview_skin"], len(transforms), "meshes, length", length, flush=True)
    return fit @ Vector((x, 0, z))


def loose_flame(skin):
    # Share the painted shape of the hovering flames, but give drifting copies
    # independent fade and flicker controls. Local +X goes from root to tip.
    source = next(o for o in skin if o.name.startswith("Ghost flame"))
    mesh = source.data.copy()
    xs = [v.co.x for v in mesh.vertices]
    mesh.transform(Matrix.Scale(1/(max(xs)-min(xs)), 4))
    mat = source.active_material.copy()
    mesh.materials.clear()
    mesh.materials.append(mat)
    nt = mat.node_tree
    own = nt.nodes.new("ShaderNodeObjectInfo")
    shader = nt.nodes["Principled BSDF"]
    nt.links.new(own.outputs["Alpha"], shader.inputs["Alpha"])
    strength = shader.inputs["Emission Strength"]
    flicker = nt.nodes.new("ShaderNodeMath")
    flicker.operation = "MULTIPLY"
    nt.links.new(strength.links[0].from_socket, flicker.inputs[0])
    nt.links.new(own.outputs["Color"], flicker.inputs[1])
    nt.links.new(flicker.outputs[0], strength)
    return mesh


class Pool:
    """Reuse meshes and objects. Each tick is a pure function of flight time."""
    def __init__(self, scene, pieces, look, lin, skin):
        self.scene = scene
        self.rows = []
        self.objects = []
        for piece in pieces:
            if piece["model"] == "ghost_flame":
                mesh = loose_flame(skin)
                self.rows.append((piece, mesh, []))
                print("Reused flame", len(mesh.loop_triangles), "triangles", flush=True)
                continue
            mesh = trail_pieces.mesh(piece["model"])
            mat = look(piece["look"])
            if piece["pattern"] == "ripple":
                mat.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 3
            if piece["pattern"] in ("split", "spray", "clusters", "chips", "embers"):
                trail_pixel.luminous_faces(mat)
            if piece["pattern"] == "drift":
                mat.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = .32
            if piece["pattern"] == "thread":
                mat.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 2.8
            if piece["pattern"] == "pixel_light":
                mat.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 1.6
            if piece["model"] == "soft":
                mat.surface_render_method = "BLENDED"
            mesh.materials.append(mat)
            if piece["model"] == "little_cow":
                assert len(mesh.loop_triangles) < 300
                for i, rgb in enumerate(piece["colors"]):
                    if i:
                        mesh.materials.append(look("paper"))
                    m = mesh.materials[i]
                    shader = m.node_tree.nodes["Principled BSDF"]
                    for key in ("Base Color", "Emission Color"):
                        socket = shader.inputs[key]
                        m.node_tree.links.remove(socket.links[0])
                        socket.default_value = lin(rgb)
                    shader.inputs["Emission Strength"].default_value = .45
                assert set(f.material_index for f in mesh.polygons) == set(range(4))
            self.rows.append((piece, mesh, []))
            print(piece["model"], len(mesh.loop_triangles), "triangles", flush=True)

    def pose(self, t, past, camera, lin):
        for piece, mesh, pool in self.rows:
            used = 0
            for at, rotation, size, color, alpha in particles(piece, t, past, camera, lin):
                if alpha <= 0:
                    continue
                if used == len(pool):
                    ob = bpy.data.objects.new(mesh.name, mesh)
                    self.scene.collection.objects.link(ob)
                    pool.append(ob)
                    self.objects.append(ob)
                ob = pool[used]
                used += 1
                ob.hide_render = False
                xyz = size if isinstance(size, tuple) else (size,)*3
                ob.matrix_world = Matrix.Translation(at) @ rotation.to_matrix().to_4x4() @ Matrix.Diagonal((*xyz, 1))
                ob.color = (*color[:3], min(1, alpha))
            for ob in pool[used:]:
                ob.hide_render = True


def spectrum(colors, age):
    x = min(.9999, max(0, age))*(len(colors)-1)
    return mix(colors[int(x)], colors[int(x)+1], x%1)


def particles(piece, t, past, camera, lin):
    rate = piece["rate"]
    colors = [Vector(lin(c)[:3]) for c in piece["colors"]]
    pattern = piece["pattern"]
    if pattern == "thread":
        # Short overlapping lengths follow bends without gaps, even under boost.
        end = past(t)[0]
        for i in range(rate):
            age = (i+1)/rate
            start, _, _, g = past(t-age)
            d = end-start
            w = piece["size"][0]*g*(1-.6*age)
            yield (start+end)/2, d.to_track_quat('Z','Y'), (w,w,d.length+.015), colors[0], 1-smooth(age)
            end = start
        return
    for j in range(math.floor((t-1)*rate)+1, math.floor(t*rate)+1):
        born = j/rate
        age = t-born
        at, right, up, g = past(born)
        rng = random.Random(j+83173)
        size = g*rng.uniform(*piece["size"])
        color = colors[j % len(colors)]
        nose = up.cross(right)
        if pattern in ("smoke", "heart"):
            # Uneven rolling lobes with a narrower luminous current curling through them.
            phase = 65*born+13*age+1.3*math.sin(7*born)+.43*math.sin(34*born)
            billow = .5+.5*math.sin(32*born+4*age+math.sin(13*born))
            core = pattern == "heart"
            angle = phase + (.75 if core else 0)
            radius = ((.38 if core else .14)+.12*billow)*g*smooth(age/.04)
            pos = at + radius*(right*math.cos(angle)+up*math.sin(angle))
            fade = 1-smooth((age-.35)/.65)
            width = size*(.61+.39*billow)*(.64+.36*smooth(age/.09))*(1-.58*age**2)
            tint = mix(colors[0], colors[1], billow**2) * rng.uniform(.68,1.2)
            alpha = (.50 if core else .78)*fade*smooth(age/.018)
            # Stretch along the projected flight path only. Across the wake the
            # cards keep their width, even looking straight down the stream.
            local = camera.inverted() @ nose
            across = math.hypot(local.x,local.y)
            turn = camera @ Quaternion(Z, math.atan2(local.y,local.x))
            length = width + across*(1.55 if core else 1.25)*g
            yield pos, turn, (length,width,1), tint, alpha
        elif pattern == "peel":
            sign = 1 if j%2 else -1
            lift = rng.uniform(-.3,.6)
            curl = math.sin(age*6+j)
            pos = at + right*(sign*piece["drift"]*age**.67) + up*(sign*1.8*smooth(age/.46)+lift*age+.34*curl)
            axis = (-nose+right*(.55*sign*curl)+up*.25).normalized()
            turn = axis.to_track_quat('X','Z') @ Quaternion((1,0,0), j+age*2.3)
            flicker = .72+.22*math.sin(age*43+j)+.06*math.sin(age*79)
            alpha = smooth(age/.08)*(1-smooth((age-.48)/.52))
            yield pos, turn, size*(.7+.36*flicker), (flicker,)*3, alpha
        elif pattern == "mist":
            tint = spectrum(colors, age*1.34)
            yield at, camera, size*(.76+.24*age), tint, .74*(1-smooth((age-.62)/.38))
        elif pattern == "drift":
            angle = rng.uniform(0, math.tau)
            outward = right*math.cos(angle)+up*math.sin(angle)
            pos = at+outward*(.16+piece["drift"]*age*rng.uniform(.42,1))-Z*(.66*age)
            axis = (outward+nose*rng.uniform(-1,1)).normalized()
            turn = Quaternion(axis, angle+age*math.radians(piece["spin"])*rng.uniform(.55,1))
            flash = rng.uniform(.21,.68)
            glint = math.exp(-((age-flash)/.041)**2)
            tint = spectrum(colors, age*1.15+rng.uniform(-.11,.11))
            tint = mix(tint, Vector((1,1,1)), glint)
            alpha = 1-smooth((age-flash-.045)/(1-flash-.045))
            yield pos, turn, size, tint, alpha
        elif pattern == "haze":
            yield at, camera, size*(.68+.32*smooth(age*4)), color, .29*(1-smooth(age))
        elif pattern == "ripple":
            diameter = size*(.61+.28*smooth(age/.12)+.11*smooth(age))
            yield at, nose.to_track_quat('Z','Y'), diameter, color, 1-smooth(age)
        elif pattern == "lift":
            # Travel with the current tail while closing the gap. Vanish clear of the hull.
            origin, r, u, scale = past(t)
            n = u.cross(r)
            pos = origin-n*mix(13, 4, smooth(age)) + u*(.17*math.sin(age*math.tau))
            basis = Matrix((r,n,u)).transposed().to_quaternion()
            turn = basis @ Quaternion(Z, -1.05+age*2.65) @ Quaternion((1,0,0), .34*math.sin(age*5))
            yield pos, turn, piece["size"][0]*scale, color, smooth(age/.18)*(1-smooth((age-.76)/.24))
        elif pattern == "pixel_light":
            yield from trail_pixel.light_field(at, age, size, camera, colors, born, nose)
        elif pattern == "clusters":
            yield from trail_pixel.clusters(at, right, up, age, size, color, j)
        elif pattern == "embers":
            yield from trail_pixel.embers(at, right, up, age, size, color, j)
        elif pattern == "chips":
            yield from trail_pixel.chips(at, right, up, age, size, color, j)
        elif pattern == "spray":
            yield from trail_pixel.spray(at, right, up, age, size, color, j)
        elif pattern == "split":
            # Read the palette from the newest cube back along the wake.
            yield from trail_pixel.split(at, right, up, age, size, colors[-j % len(colors)], j)
        else:
            raise ValueError(pattern)


def mask_materials(scene, skin, pool):
    # Preserve the actual animated alpha graph, depth ordering and camera.
    # White means light from the skin survived. Everything else contributes zero.
    scene.world.node_tree.nodes["Background"].inputs[1].default_value = 0
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    for ob in scene.objects:
        if ob.type == 'MESH' and ob not in skin and ob not in pool.objects:
            ob.hide_render = True
    white = bpy.data.materials.new("Silhouette")
    white.use_nodes = True
    nt = white.node_tree
    nt.links.new(nt.nodes.new("ShaderNodeEmission").outputs[0], nt.nodes["Material Output"].inputs[0])
    for ob in skin:
        ob.data.materials.clear()
        ob.data.materials.append(white)
    for _, mesh, _ in pool.rows:
        for mat in mesh.materials:
            nt = mat.node_tree
            alpha = nt.nodes["Principled BSDF"].inputs["Alpha"].links[0].from_socket
            blend = nt.nodes.new("ShaderNodeMixShader")
            black = nt.nodes.new("ShaderNodeEmission")
            black.inputs[0].default_value = (0,0,0,1)
            nt.links.new(alpha, blend.inputs[0])
            nt.links.new(nt.nodes.new("ShaderNodeBsdfTransparent").outputs[0], blend.inputs[1])
            nt.links.new(black.outputs[0], blend.inputs[2])
            nt.links.new(blend.outputs[0], nt.nodes["Material Output"].inputs[0])


def render(scene, path, measure=False):
    scene.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)
    if measure:
        image = bpy.data.images.load(str(path), check_existing=False)
        pixels = np.empty(len(image.pixels), dtype=np.float32)
        image.pixels.foreach_get(pixels)
        bpy.data.images.remove(image)
        return pixels[::4]


def preview(scene, rig, tail, spec, name, out, stills, fps, life, normal, boost, frame_at, growth, aim, look, lin):
    assert life == 1 and all(p["life"] == [1,1] for p in spec["pieces"])
    skin = set(rig.children)
    if name == "pixel_burst":
        trail_pixel.bloom(scene)
    pool = Pool(scene, spec["pieces"], look, lin, skin)
    # Keep the moving side camera clear of foreground scenery.
    for ob in scene.objects:
        if ob.type == "MESH" and ob not in skin and abs(ob.location.x) > 40:
            ob.location.x *= 4
    # Each four-second shot starts at cruise and then boosts.
    hz = 1200
    def speed(t):
        return mix(normal, boost, smooth((t%4-1.65)/.5)*(1-smooth((t%4-3.55)/.45)))
    distance = np.cumsum([speed(i/hz-1)/hz for i in range(13*hz+2)])
    def flight(t):
        x = (t+1)*hz
        i = int(x)
        return frame_at(mix(distance[i], distance[i+1], x-i), speed(t))
    def past(t):
        p, right, nose, up = flight(t)
        return p + nose*tail.y + up*tail.z, right, up, growth(speed(t))
    def pose(f):
        t = f/fps
        p, right, nose, up = flight(t)
        rig.matrix_world = Matrix.Translation(p) @ Matrix((right,nose,up)).transposed().to_4x4()
        if t < 4:
            aim(p-nose*24+Z*6, p+nose*60, 70)
        elif t < 8:
            side = nose.cross(Z).normalized()
            back = past(t-1)[0]
            mid = (p+back)/2
            distance_side = (p-back).length*.80+17
            eye = mid+side*distance_side-nose*23+Z*(distance_side*.46)
            if name == "spirit_wake":
                zoom = 1-smooth((t-4.96)/1.13)
                target = past(t-min(.76,max(0,t-11/2.6)))[0]-nose*3
                eye, mid = approach(eye, mid, target, side*15-nose*8+Z*4, zoom)
            if name == "shard_dust":
                # Follow one chip through its glint, then pull back to see the full colour change.
                zoom = 1-smooth((t-4.66)/1.12)
                target = past(t-min(.80, max(0, t-4.02)))[0]
                eye, mid = approach(eye, mid, target, side*12-nose*5+Z*3, zoom)
            if name == "beam_rings":
                zoom = smooth((t-5.05)/.95)*(1-smooth((t-7)/.9))
                target = past(t)[0]-nose*mix(13,4,smooth(t-6))
                eye, mid = approach(eye, mid, target, side*8-nose*3+Z*1.6, zoom)
            aim(eye, mid, 40)
        else:
            aim(p-nose*30+Z*4.5, p, 70)
        pool.pose(t, past, scene.camera.matrix_world.to_quaternion(), lin)

    frames = stills or range(12*fps)
    with tempfile.TemporaryDirectory(prefix="mythical-") as temp:
        work = Path(temp)
        for f in frames:
            pose(f)
            render(scene, out/f"{name}-f{f:03}.png" if stills else work/f"f{f:04}.png")
        checks = [f for f in frames if f >= 8*fps]
        if checks:
            if name == "pixel_burst":
                scene.compositing_node_group = None
            mask_materials(scene, skin, pool)
            scores = []
            for f in checks:
                pose(f)
                covered = render(scene, work/"with.png", True)
                for ob in pool.objects:
                    ob.hide_render = True
                clean = render(scene, work/"clear.png", True)
                assert clean.sum() > 100
                # Count both surviving light and the area retaining at least half its contrast.
                kept = np.minimum(covered, clean).sum()/clean.sum()
                clear = clean[covered >= .5*clean].sum()/clean.sum()
                scores.append((min(kept, clear), f, kept, clear))
            for score, f, kept, clear in scores:
                print(f"Visibility {f} {score:.6f} transmission {kept:.6f} clear {clear:.6f}")
            score, f, _, _ = min(scores)
            print(f"Worst visible {100*score:.3f}% frame {f} of {len(checks)} checked", flush=True)
            if score < .75:
                raise ValueError("Thin the trail before review")
        if not stills:
            subprocess.run(["ffmpeg","-y","-loglevel","error","-framerate",str(fps),"-i",str(work/"f%04d.png"),
                            "-c:v","libx264","-pix_fmt","yuv420p","-crf","18","-movflags","+faststart",
                            str(out/(name+".mp4"))], check=True)
    print("DONE", name, flush=True)
