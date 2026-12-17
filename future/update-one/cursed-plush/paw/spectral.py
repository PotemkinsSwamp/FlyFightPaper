"""Preserve the exact original school supplies, remap their baked vertex colors to violet."""
from pathlib import Path
import bpy,json,struct,math
import numpy as np
from mathutils import Vector
here=Path(__file__).resolve().parent
art=here.parents[3]/'assets/models/toys'
out=here/'ghost'
out.mkdir(exist_ok=True)
inputs={'pencil-b':'pencil','crayon':'crayon','eraser':'missile','gatling-b':'band','popper':'lead','spitball':'wad','paperclip':'wire','thumbtack':'pin','staple':'staple','pellet':'pellet'}
for name,part in inputs.items():
    src=art/('weapon-'+name)
    key={'pencil-b':'pencil','gatling-b':'rubber'}.get(name,name)
    base=json.loads((src/'upload.json').read_text())['meshes'][part]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(src/'parts'/(part+'.fbx')))
    obj,=[ob for ob in bpy.context.scene.objects if ob.type=='MESH']
    mesh=obj.data
    mesh.calc_loop_triangles()
    v=np.array([tuple(obj.matrix_world@p.co) for p in mesh.vertices])[:,[0,2,1]]*[1,1,-1]
    size=np.ptp(v,axis=0)
    print(key,base['initial'],size.round(4),len(mesh.loop_triangles),list(mesh.color_attributes.keys()))
    assert np.allclose(size*100,base['initial'],atol=.0001)
    v-=(v.min(0)+v.max(0))*.5
    coords=v/size+.5
    # The base game's EffectRotation already undoes the importer turn.
    # Restore that local basis when replacing only the visual mesh.
    axes=(1,-1,-1) if key=='pellet' else (-1,1,-1)
    v*=axes
    normals=obj.matrix_world.to_3x3().inverted().transposed()
    ink=mesh.color_attributes.active_color
    count=len(mesh.loop_triangles)
    with (out/(key+'.mesh')).open('wb') as file:
        file.write(b'version 2.00\n'+struct.pack('<HBBII',12,36,12,3*count,count))
        for tri in mesh.loop_triangles:
            lum=.55
            if ink:
                shades=[ink.data[i].color_srgb[:3] for i in (tri.loops if ink.domain=='CORNER' else tri.vertices)]
                lum=np.mean(shades,axis=0)@[.24,.5,.26]
            band=int(np.clip(lum*4,0,3))
            for j,i in zip(tri.vertices,tri.loops):
                x,y,z=coords[j]
                normal=(normals@mesh.corner_normals[i].vector).normalized()
                n=(normal.x*axes[0],normal.z*axes[1],-normal.y)
                tangent=Vector(n).orthogonal().normalized()
                uv=(.005+.99*z,(band+.05+.58*y+.32*x)*.25)
                file.write(struct.pack('<8f4b',*(v[j]*100),*n,*uv,*[round(127*a) for a in tangent],127))
        file.write(np.arange(3*count,dtype='<u4').tobytes())
# Four bands preserve the light and dark marks from the original supplies.
y,x=np.mgrid[0:512,0:512]/512
y=1-y
band=np.minimum(3,np.floor(y*4))
y=y*4-band
a=x*8+y*3
flow=.16*np.sin(a+np.sin(y*10))+.06*np.sin(x*14-y*9)
mist=y-.52-flow
light=np.exp(-(mist/.14)**2)*.37
for j in range(5):
    u=mist+.19*np.sin(j*1.83+a*.76)+.078*np.sin(17*x+j)
    light+=np.exp(-(u/(.011+.004*j))**2)*(.35+.12*np.sin(j+8*x))
glow=np.clip(.105*band+light+.055*np.cos(y*25+x*14),0,1)
rgb=np.array([.38,.066,.78])+glow[:,:,None]*np.array([.59,.73,.22])
pixels=np.dstack((rgb,np.ones_like(x)))
image=bpy.data.images.new('Ghost',width=512,height=512,alpha=False)
image.pixels.foreach_set(pixels.astype('f').ravel())
image.filepath_raw=str(out/'Spirit.png')
image.file_format='PNG'
image.save()
