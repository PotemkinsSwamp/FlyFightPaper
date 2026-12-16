# The real starter plane in any pose, for picture references: blender -b --factory-startup --python plane_pose.py -- OUT_FOLDER
# (change the camera and root.rotation_euler at the bottom; nose points to +Y, red half left, blue half right)
# the real starter plane from the game's own pieces, posed for picture references
import sys, os, bpy, math
import numpy as np
from mathutils import Vector, Euler
ROOT='D:/FlyFightPaper'; sys.path.insert(0,ROOT+'/tools/art'); import plane_assembly as pa
OUT=sys.argv[sys.argv.index('--')+1]
L=dict(pa.PREVIEW_BUILDS['starter']); L['weapon_mounts']=['pellet','pellet']; L.pop('utility',None)
def to_bl(p): return Vector((p[0],-p[2],p[1]))
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
srgb=lambda r,g,b: tuple(((c/255)/12.92 if c/255<=.04045 else ((c/255+.055)/1.055)**2.4) for c in (r,g,b))
RED,BLUE,WHITE=srgb(214,70,64),srgb(60,120,220),(.9,.9,.9)
def mat(n,base,rgb,tinted):
    m=bpy.data.materials.new(n); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']; b.inputs['Roughness'].default_value=.75
    c=base+'-color.png'
    if base and os.path.exists(c):
        t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(c); mix=nt.nodes.new('ShaderNodeMix'); mix.data_type='RGBA'; mix.blend_type='MULTIPLY'; mix.inputs['Factor'].default_value=1
        nt.links.new(t.outputs[0],mix.inputs['A']); mix.inputs['B'].default_value=(*(rgb if tinted else (1,1,1)),1); nt.links.new(mix.outputs['Result'],b.inputs['Base Color'])
        nm=nt.nodes.new('ShaderNodeNormalMap'); t2=nt.nodes.new('ShaderNodeTexImage'); t2.image=bpy.data.images.load(base+'-normal.png'); t2.image.colorspace_settings.name='Non-Color'; nt.links.new(t2.outputs[0],nm.inputs['Color']); nt.links.new(nm.outputs[0],b.inputs['Normal'])
    else: b.inputs['Base Color'].default_value=(*rgb,1)
    return m
root=bpy.data.objects.new('plane',None); sc.collection.objects.link(root)
for p in pa.assemble(L):
    f=p['fbx']
    if not f or not os.path.exists(f): print('no mesh',p['name']); continue
    before=set(bpy.data.objects); bpy.ops.import_scene.fbx(filepath=str(f)); new=[o for o in bpy.data.objects if o not in before]; ms=[o for o in new if o.type=='MESH']
    for o in bpy.data.objects: o.select_set(o in ms)
    bpy.context.view_layer.objects.active=ms[0]; bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM')
    for o in new:
        if o.type!='MESH': bpy.data.objects.remove(o)
    if len(ms)>1: bpy.ops.object.join()
    ob=bpy.context.view_layer.objects.active; bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    raw=np.array([(v.co.x,v.co.z,-v.co.y) for v in ob.data.vertices]); lo,hi=raw.min(0),raw.max(0)
    w=np.array(p['centre'])+(raw-(lo+hi)/2)*np.array(p['size'])/np.maximum(hi-lo,1e-6)
    for v,q in zip(ob.data.vertices,w): v.co=to_bl(q)
    n=p['name']; base=str(f)[:-4]; left=p['centre'][0]<-.01 or n.endswith('-L'); right=p['centre'][0]>.01 or n.endswith('-R')
    gun=p['slot'] and 'weapon' in str(p['slot'])
    rgb=WHITE if ('accent' in n or 'sticker' in n) else RED if left else BLUE
    if 'tape' in n or 'elastic' in n: rgb=srgb(255,212,20)
    
    if 'sticker' in n and right:
        co=ob.data.vertices; c0=sum((v.co for v in co),Vector())/len(co); bpy.data.objects.remove(ob)
        bpy.ops.mesh.primitive_cylinder_add(vertices=64,radius=1.0,depth=.07); ob=bpy.context.active_object
        for v in ob.data.vertices: v.co=v.co+c0
    ob.data.materials.clear(); ob.data.materials.append(mat(n,base,rgb,not gun)); ob.parent=root
sc.render.engine='CYCLES'; sc.cycles.samples=48; sc.cycles.use_denoising=True; sc.render.resolution_x,sc.render.resolution_y=1200,800
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.55,.6,.66,1); w.node_tree.nodes['Background'].inputs[1].default_value=.9
sun=bpy.data.objects.new('s',bpy.data.lights.new('s','SUN')); sun.data.energy=3.2; sun.data.angle=.1; sun.rotation_euler=Euler((math.radians(40),math.radians(-25),0)); sc.collection.objects.link(sun)
sc.view_settings.view_transform='Standard'
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera=cam
pts=[v.co for o in bpy.data.objects if o.type=='MESH' for v in o.data.vertices]; c=sum(pts,Vector())/len(pts); R=max((p-c).length for p in pts)

cam.data.lens=60; cam.location=c+Vector((0,-.55,1.5)).normalized()*R*3.6; cam.rotation_euler=(c-cam.location).to_track_quat('-Z','Y').to_euler()
root.rotation_euler=Euler((math.radians(8),math.radians(-14),math.radians(-52))); sc.render.filepath=OUT+'/held-plane.png'; bpy.ops.render.render(write_still=True)
