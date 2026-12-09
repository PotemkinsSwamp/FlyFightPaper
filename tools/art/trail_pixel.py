"""Pixel Burst. The same timed 3D pieces drive the study and the flight preview."""
import math
import random
import bpy
from mathutils import Quaternion, Vector


def ease(x):
    x = min(1, max(0, x))
    return x*x*(3-2*x)


def luminous_faces(mat):
    """Give each cube a coloured shaded face, a fine luminous bevel and a hot top reflection."""
    nt = mat.node_tree
    shader = nt.nodes["Principled BSDF"]
    own = next(n for n in nt.nodes if n.type == 'OBJECT_INFO')
    def node(kind, *values):
        n = nt.nodes.new('ShaderNode'+kind)
        for socket, value in zip(n.inputs, values):
            if isinstance(value, bpy.types.NodeSocket):
                nt.links.new(value, socket)
            else:
                socket.default_value = value
        return n
    def op(name, a, b):
        n = node('Math', a, b)
        n.operation = name
        return n.outputs[0]
    def vec(name, a, b):
        n = node('VectorMath', a, b)
        n.operation = name
        return n.outputs[0]
    coords = node('TexCoord').outputs['Generated']
    xyz = node('SeparateXYZ', coords)
    x,y,z = [op('ABSOLUTE', op('SUBTRACT', s, .5), 0) for s in xyz.outputs]
    # The second largest local coordinate approaches .5 along all twelve edges.
    edge = op('MAXIMUM',op('MINIMUM',x,y),op('MINIMUM',z,op('MAXIMUM',x,y)))
    rim = op('POWER',op('MINIMUM',1,op('MULTIPLY',edge,2)),45)
    radius = op('ADD',op('MULTIPLY',x,x),op('MULTIPLY',y,y))
    radius = op('ADD',op('MULTIPLY',radius,.28),op('MULTIPLY',op('MAXIMUM',x,y),.11))
    hot = op('MULTIPLY',op('POWER',xyz.outputs[2],12),op('EXPONENT',op('MULTIPLY',radius,-83),0))
    normal = node('SeparateXYZ',node('NewGeometry').outputs['Normal'])
    top = op('MAXIMUM',0,normal.outputs[2])
    shade = op('ADD',.30,op('ADD',op('MULTIPLY',normal.outputs[0],.17),op('MULTIPLY',top,1.63)))
    # A little transmitted colour gathers just beneath the bright top face.
    shade = op('ADD',shade,op('MULTIPLY',op('POWER',xyz.outputs[2],4),.46))
    middle = op('ADD',op('MINIMUM',op('MULTIPLY',x,x),op('MULTIPLY',y,y)),op('MULTIPLY',z,z))
    glow = op('EXPONENT',op('MULTIPLY',middle,-10),0)
    shade = op('ADD',shade,op('MULTIPLY',glow,.68))
    light = op('ADD',shade,op('MULTIPLY',rim,6.2))
    white = op('ADD',op('MULTIPLY',hot,3.7),op('MULTIPLY',rim,.18))
    rgb = vec('ADD',vec('MULTIPLY',own.outputs['Color'],light),white)
    nt.links.new(rgb,shader.inputs['Emission Color'])
    shader.inputs['Emission Strength'].default_value = 1
    base = shader.inputs['Base Color']
    nt.links.remove(base.links[0])
    base.default_value = (0,0,0,1)
    shader.inputs['Specular IOR Level'].default_value = .06
    shader.inputs['Roughness'].default_value = .32


def bloom(scene):
    tree = bpy.data.node_groups.new('Pixel light','CompositorNodeTree')
    tree.interface.new_socket(name='Image',in_out='OUTPUT',socket_type='NodeSocketColor')
    source = tree.nodes.new('CompositorNodeRLayers')
    halo = tree.nodes.new('CompositorNodeGlare')
    halo.inputs['Type'].default_value = 'Fog Glow'
    halo.inputs['Quality'].default_value = 'High'
    halo.inputs['Threshold'].default_value = 1.05
    halo.inputs['Saturation'].default_value = 1.45
    halo.inputs['Size'].default_value = .40
    halo.inputs['Strength'].default_value = 1.65
    output = tree.nodes.new('NodeGroupOutput')
    tree.links.new(source.outputs['Image'],halo.inputs['Image'])
    tree.links.new(halo.outputs['Image'],output.inputs['Image'])
    scene.compositing_node_group = tree


def split(at, right, up, age, size, color, seed):
    # Each group of four opens slowly. Its descendants inherit its moving centre.
    stage = min(2, int(age*3))
    nose = up.cross(right)
    turn = Quaternion(up, -.37+.04*math.sin(seed+age*3)) @ Quaternion(right, .235)
    if not stage:
        yield at, turn, size*(.93+.07*ease(age/.06)), color, 1
        return
    for i in range(4):
        a,b = (1 if i&1 else -1), (1 if i&2 else -1)
        gap = size*(.224+.035*ease((age-1/3)*3))
        centre = at + turn @ (right*a+nose*b+up*b*.34)*gap
        if stage == 1:
            yield centre, turn, size*.39, color, 1
            continue
        for k in range(4):
            rng = random.Random(7919*seed+17*i+k)
            fade = 1-ease((age-.71)/.29)
            if age > rng.uniform(.85,1):
                continue
            offset = (right*rng.uniform(-1,1)+up*rng.uniform(-.7,.7)+nose*rng.uniform(-1,1))
            yield centre+offset*size*.44*(1-fade), turn @ Quaternion(up,age*k), size*.14*fade, color, 1


def spray(at, right, up, age, size, color, seed):
    # A continuous sleeve of independently tumbling chips fills the spaces
    # between generations. Taper their orbit and size into blinking dust.
    rng = random.Random(seed*997+517)
    theta = rng.random()*math.tau + age*1.6
    radius = (.30+.70*rng.random())*(.32+.68*ease(age/.084))
    taper = 1-ease((age-.47)/.53)
    radius *= 1.22*taper+.07
    lateral = math.cos(theta)
    lateral = math.copysign(.57+.43*abs(lateral),lateral) if rng.random()<.73 else lateral
    pos = at+radius*(right*lateral+.46*up*math.sin(theta))
    turn = Quaternion(up,theta+age*2) @ Quaternion(right,rng.uniform(-1,1)+age)
    scale = (.13+.55*rng.random()**4)*(.12+.88*taper)*(.57+.43*ease(age/.056))
    if age < rng.uniform(.89,1):
        yield pos, turn, size*scale, color, 1


def light_field(at, age, size, camera, colors, born, nose):
    # Overlapping soft light follows the colour sequence and dies with the dust.
    phase = -born*10
    i = math.floor(phase)
    color = colors[i%3].lerp(colors[(i+1)%3], ease(phase-i))
    color = Vector(tuple(c**2 for c in color))
    taper = 1-ease((age-.49)/.51)
    width = size*(.36+.64*ease(age/.068))*(.24+.76*taper)
    # End-on cards overlap many more neighbours. Compensate for their projected
    # spacing so the glow stays continuous in profile without fogging the cubes.
    axis = camera.inverted() @ nose
    spacing = math.hypot(axis.x,axis.y)
    opacity = .008+.65*spacing**3+.04*(1-ease(age/.22))
    color = Vector((.005,.76,1)).lerp(color,ease(age/.045))
    color = color.lerp(Vector((.09,.045,.68)),.52*(1-spacing))
    yield at, camera, width, color, opacity*taper*(.44+.56*math.sin(math.pi*phase)**2)


def clusters(at, right, up, age, size, color, seed):
    # Smaller clusters break away on alternating sides between the main splits.
    side = 1 if seed%2 else -1
    fade = 1-ease((age-.58)/.36)
    radius = (.90 if side>0 else .83)*ease(age/.14)*fade
    centre = at+right*side*radius+up*.13*math.sin(seed)
    turn = Quaternion(up,-.49+age*.27) @ Quaternion(right,.15)
    width = size*(.25+.75*ease((age-.13)/.21))*fade
    if width<.02:
        return
    for i in (-1,1):
        for j in (-1,1):
            pos = centre + turn @ (right*i+(up*.53+up.cross(right))*j)*(width*.56)
            yield pos, turn, width, color, 1


def chips(at, right, up, age, size, color, seed):
    # Larger debris occupies the outer edges of the stream between the split groups.
    rng = random.Random(541*seed+991)
    side = rng.choice((-1,1))
    spread = ease(age/.10)*(1-ease((age-.42)/.55))
    pos = at + spread*(right*side*rng.uniform(.87,1.20)+up*rng.uniform(-.73,.73))
    turn = Quaternion(up,seed+age*2.4) @ Quaternion(right,rng.uniform(-1,1)+age)
    if spread > .02:
        yield pos, turn, size*spread*.41, color, 1


def embers(at, right, up, age, size, color, seed):
    # Dense hot fragments leave with the large cubes and cool into fine glitter.
    rng = random.Random(seed*613+53)
    angle = rng.random()*math.tau
    radius = (.42+.58*rng.random())*(.45+.57*ease(age/.065))
    lateral = math.cos(angle)
    pos = at+radius*(right*math.copysign(.72+.28*abs(lateral),lateral)+up*.45*math.sin(angle))
    turn = Quaternion(up,angle+age*3) @ Quaternion(right,seed+age*1.5)
    scale = ease(age/.028)*(1-ease(age/.205))*.76
    if scale > .025:
        yield pos, turn, size*scale, color, 1
