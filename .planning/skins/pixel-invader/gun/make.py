"""Static arcade accessory. Run in Blender background with the absolute script path.
The saved asset is one mesh. The mounted preview uses temporary scene copies only.
"""
from pathlib import Path
import bpy, bmesh, numpy as np
from mathutils import Vector
G=Path(__file__).resolve().parent
R=G.parent/'build/r03'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
s=bpy.context.scene
def obj(name,data):
    ob=bpy.data.objects.new(name,data)
    s.collection.objects.link(ob)
    return ob
v=[];faces=[];uv=[]
def block(bounds,light):
    start=len(v)
    for i in range(8):
        v.append(tuple(bounds[j][(i>>j)&1]/480 for j in range(3)))
    for k,face in enumerate([(0,4,6,2),(1,3,7,5),(0,1,5,4),(2,6,7,3),(0,2,3,1),(4,5,7,6)]):
        a,b=(1,1) if light is True and k==0 else (0,1) if light else (0,0) if k==0 else (1,0)
        for tri in [(0,1,2),(0,2,3)]:
            faces.append([start+face[t] for t in tri])
            uv.extend([((a+.025+.95*(t in (1,2)))/2,(b+.025+.95*(t>=2))/2) for t in tri])
block([(-14,14),(-14,14),(-28,0)],False)
block([(-14.8,-12.8),(-7,7),(-21,-7)],True)
# The back square (Alan 2026-12-09): all magenta, lit with the screen, so the gun reads as on from behind too.
block([(12.8,14.8),(-5,5),(-19,-9)],'pink')
me=bpy.data.meshes.new('Arcade cube')
me.from_pydata(v,[],faces);me.update()
assert not me.validate() and len(me.polygons)==36
bm=bmesh.new();bm.from_mesh(me)
assert all(e.is_manifold and e.is_contiguous for e in bm.edges) and bm.calc_volume(signed=True)>0
bm.free()
me.uv_layers.new().data.foreach_set('uv',np.asarray(uv,np.float32).ravel())
ob=obj('Pixel Invader cube',me)
mat=bpy.data.materials.new('White pink pixel');mat.use_nodes=True
me.materials.append(mat);nt=mat.node_tree;bs=nt.nodes.get('Principled BSDF')
bs.inputs['Roughness'].default_value=.79;bs.inputs['Specular IOR Level'].default_value=.04
y,x=np.mgrid[:512,:512]/511-.5
d=np.maximum(abs(x),abs(y))/.95
halo=np.exp(-np.maximum(d-.23,0)**2/.013)
rim=np.exp(-((d-.50)/.035)**2)
col=np.zeros((1024,1024,3));gl=np.zeros_like(col)
col[:512,:512]=[31,22,68]+halo[:,:,None]*[211,-13,125]
gl[:512,:512]=(.75*halo)[:,:,None]
col[:512,512:]=(1-.09*np.exp(-((d-.5)/.05)**2))[:,:,None]*[31,25,72]
col[512:,:512]=[255,30,196];gl[512:,:512]=.9
col[512:,512:]=[255,235,249]-rim[:,:,None]*[0,60,12];gl[512:,512:]=1
def texture(name,arr,colour,y):
    im=bpy.data.images.new(name,1024,1024,alpha=False)
    im.colorspace_settings.name='sRGB' if colour else 'Non-Color'
    if colour:
        a=arr/255
        arr=np.where(a<=.04045,a/12.92,((a+.055)/1.055)**2.4)
    im.pixels.foreach_set(np.dstack((arr,np.ones((1024,1024)))).astype('f').ravel())
    im.filepath_raw=str(G/(name+'.png'));im.file_format='PNG';im.save();im.pack();im.filepath='//'+name+'.png'
    t=nt.nodes.new('ShaderNodeTexImage');t.image=im;t.location=(-720,y)
    return t.outputs[0]
c=texture('cube-color',col,True,400)
g=texture('cube-glow',gl,False,40)
n=texture('cube-normal',np.broadcast_to([.5,.5,1],col.shape),False,-300)
nm=nt.nodes.new('ShaderNodeNormalMap');nm.location=(-330,-320)
nt.links.new(n,nm.inputs['Color']);nt.links.new(nm.outputs[0],bs.inputs['Normal'])
nt.links.new(c,bs.inputs['Base Color']);nt.links.new(c,bs.inputs['Emission Color'])
gain=nt.nodes.new('ShaderNodeMath');gain.operation='MULTIPLY';gain.inputs[1].default_value=1.65;gain.location=(-320,20)
nt.links.new(g,gain.inputs[0]);nt.links.new(gain.outputs[0],bs.inputs['Emission Strength'])
s.render.engine='CYCLES';s.cycles.samples=12;s.cycles.max_bounces=2
s.view_settings.view_transform='Standard';s.render.resolution_percentage=100
s.render.resolution_x=1000;s.render.resolution_y=860
s.world=bpy.data.worlds.new('Sky');s.world.use_nodes=True
s.world.node_tree.nodes.get('Background').inputs[0].default_value=(.31,.58,.87,1)
sun=obj('Light',bpy.data.lights.new('Light','SUN'));sun.data.energy=2.2;sun.rotation_euler=(.5,0,1.22)
cam=obj('Camera',bpy.data.cameras.new('Camera'));s.camera=cam
cam.location=(-.2,-.125,.055);cam.data.clip_start=.0001;cam.data.type='ORTHO';cam.data.ortho_scale=.134
cam.rotation_euler=(Vector((0,0,-14/480))-cam.location).to_track_quat('-Z','Y').to_euler()
ob.select_set(True);bpy.context.view_layer.objects.active=ob
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            sp=area.spaces.active;sp.region_3d.view_distance=.16;sp.region_3d.view_location=(0,0,-14/480)
            sp.region_3d.view_rotation=cam.rotation_euler.to_quaternion()
            sp.shading.color_type='TEXTURE';sp.overlay.show_overlays=False
s.render.filepath='//preview.png'
bpy.ops.wm.save_as_mainfile(filepath=str(G/'model.blend'))
s.render.filepath=str(G/'preview.png');bpy.ops.render.render(write_still=True)
cam.location=(.2,.125,.055);cam.rotation_euler=(Vector((0,0,-14/480))-cam.location).to_track_quat('-Z','Y').to_euler()
s.render.filepath=str(G/'preview-back.png');bpy.ops.render.render(write_still=True)
# Open the saved plane and show one cosmetic copy on each inner point.
# The preview scene is never saved over either asset.
bpy.ops.wm.open_mainfile(filepath=str(R/'model.blend'))
s=bpy.context.scene
with bpy.data.libraries.load(str(G/'model.blend'),link=False) as (src,dst):
    dst.objects=['Pixel Invader cube']
for j in (1,2):
    o=dst.objects[0].copy();s.collection.objects.link(o)
    o.location=bpy.data.objects['Gun'+str(j)].matrix_world.translation
s.render.filepath=str(G/'on-plane.png');bpy.ops.render.render(write_still=True)

s.camera.data.type='ORTHO';s.camera.data.ortho_scale=1.04
s.camera.location=(-2.2,0,-.32)
s.camera.rotation_euler=(Vector((.5,0,.045))-s.camera.location).to_track_quat('-Z','Y').to_euler()
s.render.resolution_x=1500;s.render.resolution_y=520
s.render.filepath=str(G/'both.png');bpy.ops.render.render(write_still=True)
