# Simple town toys: SMALL=.06 blender -b --factory-startup --python tools/art/slim_toys.py -- OUT car-van:0.5 ... (name:most it may be off, in percent of its length; SMALL = the same as a share of a small piece's own size). Writes OUT/<name>.fbx and pictures, old and new, near and far. The set of 2026-12-26: cars 0.5 with SMALL=.06; street-lamp 0.8, tree-bushy 3.2, tree-lollipop 2, tree-pine 2.8 with SMALL=.1
import bpy,sys,math,numpy as np,os
from mathutils import Vector
from mathutils.bvhtree import BVHTree
a=sys.argv[sys.argv.index('--')+1:]; OUT=a[0]; os.makedirs(OUT,exist_ok=True)
T='D:/FlyFightPaper-upgrades/assets/models/toys/'
def load(n):
    bpy.ops.import_scene.fbx(filepath=T+n+'/'+n+'.fbx')
    o=[x for x in bpy.context.selected_objects if x.type=='MESH'][0]; return o
def tris(me): me.calc_loop_triangles(); return len(me.loop_triangles)
def tree(ob):
    me=ob.data; me.calc_loop_triangles(); return BVHTree.FromPolygons([v.co[:] for v in me.vertices],[tuple(t.vertices) for t in me.loop_triangles],epsilon=0)
def pts(me,k=6000):
    me.calc_loop_triangles(); V=np.array([v.co[:] for v in me.vertices]); F=np.array([t.vertices[:] for t in me.loop_triangles]); P=V[F]
    ar=np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1); r=np.random.default_rng(1); i=r.choice(len(F),k,p=ar/ar.sum()); u=r.random((k,2)); u[u.sum(1)>1]=1-u[u.sum(1)>1]
    return P[i,0]+u[:,:1]*(P[i,1]-P[i,0])+u[:,1:]*(P[i,2]-P[i,0])
def mat(n):
    m=bpy.data.materials.new(n); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']; t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(T+n+'/color.png'); nt.links.new(t.outputs[0],b.inputs['Base Color']); b.inputs['Roughness'].default_value=.3; m.use_backface_culling=True; return m
def render(o,path,dist,cull=True):
    s=bpy.context.scene; L=max(o.dimensions); c=sum((o.matrix_world@Vector(b) for b in o.bound_box),Vector())/8
    cam=s.camera; d=Vector((1,-1.3,.7)).normalized(); cam.location=c+d*L*dist; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); cam.data.clip_end=1e6; cam.data.clip_start=L*.01
    s.render.filepath=path; bpy.ops.render.render(write_still=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene; s.render.engine='BLENDER_EEVEE' if 'BLENDER_EEVEE' in [e.identifier for e in s.render.bl_rna.properties['engine'].enum_items] else 'BLENDER_EEVEE_NEXT'
s.render.resolution_x=s.render.resolution_y=700; s.view_settings.view_transform='Standard'
w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.6,.75,.9,1); w.node_tree.nodes['Background'].inputs[1].default_value=.6
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); s.collection.objects.link(cam); s.camera=cam
sun=bpy.data.objects.new('s',bpy.data.lights.new('s','SUN')); sun.data.energy=2.5; sun.rotation_euler=(.6,.3,.4); s.collection.objects.link(sun)
for spec in a[1:]:
    n,r=spec.split(':'); r=float(r)
    o=load(n); m=mat(n); o.data.materials.clear(); o.data.materials.append(m); n0=tris(o.data); L=max(o.dimensions)
    render(o,f'{OUT}/{n}-old.png',2.2); render(o,f'{OUT}/{n}-oldfar.png',6)
    p=pts(o.data); src=tree(o)
    q=o.copy(); q.data=o.data.copy(); s.collection.objects.link(q)
    tol=r/100*max((max(v.co[i] for v in o.data.vertices)-min(v.co[i] for v in o.data.vertices)) for i in range(3)); LL0=tol/r*100
    import bmesh
    up=o.matrix_world.to_3x3().inverted()@Vector((0,0,1)); up.normalize()
    rng=np.random.default_rng(1); W3=[(i+.08,j+.08,8-i-j+.08) for i in range(9) for j in range(9-i)]; D=rng.normal(size=(500,3)); D/=np.linalg.norm(D,axis=1)[:,None]; D=[Vector(d) for d in D if Vector(d).dot(up)>-.1]
    # the light falls by the old surface directions: carried along on every corner, since welding forgets them
    at=o.data.attributes.new('N0','FLOAT_VECTOR','CORNER'); at.data.foreach_set('vector',np.array([c.vector[:] for c in o.data.corner_normals],dtype=np.float32).ravel())
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.triangulate(bm,faces=bm.faces); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=LL0*1e-5); bm.faces.ensure_lookup_table()
    dead=[]
    for f in bm.faces:
        P=[l.vert.co for l in f.loops]; hit=False
        for w3 in W3:
            c=sum((p*k for p,k in zip(P,w3)),Vector())/sum(w3)+f.normal*LL0*2e-4
            if any(d.dot(f.normal)>.02 and src.ray_cast(c,d)[0] is None for d in D): hit=True; break
        if not hit: dead.append(f)
    nd=len(dead); bmesh.ops.delete(bm,geom=dead,context='FACES'); bm.to_mesh(q.data); bm.free()
    bpy.ops.object.select_all(action='DESELECT'); q.select_set(True); bpy.context.view_layer.objects.active=q
    bpy.ops.mesh.separate(type='LOOSE'); parts=list(bpy.context.selected_objects)
    for k in list(parts) if n.startswith('car-') else []:
        # wheels, hubcaps, round lights and bumpers: a clean simple shape in the piece's own colour instead of a thinned one
        me=k.data; me.calc_loop_triangles(); A=np.array([v.co[:] for v in me.vertices]); lo,hi=A.min(0),A.max(0); D3=hi-lo; big=np.sort(D3)
        thin=int(D3.argmin()); round_=big[1]>big[2]*.9 and big[0]<big[2]*.5 and big[2]<LL0*.3; bar=big[2]<LL0*.5 and big[1]<LL0*.07 and not round_
        far=np.linalg.norm(np.delete(A-(lo+hi)/2,thin,1),axis=1).max(); round_=round_ and far<big[2]*.56
        if not bar and not round_ and big[1]>LL0*.1 and big[2]<LL0*.4 and 60<tris(me)<120: # a window's frame, in the body's own colour: not missed
            parts.remove(k); bpy.data.objects.remove(k); continue
        if not (round_ or bar): continue
        f=max(me.polygons,key=lambda f:f.area); uv0=sum((me.uv_layers.active.data[l].uv for l in f.loop_indices),Vector((0,0)))/len(f.loop_indices)
        c=(lo+hi)/2; b=bmesh.new()
        if bar:
            bmesh.ops.create_cube(b,size=1); [setattr(v,'co',Vector([c[i]+v.co[i]*D3[i] for i in range(3)])) for v in b.verts]
        else:
            side=1 if c[thin]>(max(v[thin] for v in [Vector(x) for x in o.bound_box])+min(v[thin] for v in [Vector(x) for x in o.bound_box]))/2 else -1
            N=10 if big[2]>LL0*.1 else 6; u,w2=[i for i in range(3) if i!=thin]; R=1/math.cos(math.pi/N)**.5; rings=[]
            for z in (side,-side):
                ring=[]
                for i in range(N):
                    t=(i+.5)/N*2*math.pi; q3=[0,0,0]; q3[thin]=c[thin]+z*D3[thin]/2; q3[u]=c[u]+math.cos(t)*D3[u]/2*R; q3[w2]=c[w2]+math.sin(t)*D3[w2]/2*R; ring.append(b.verts.new(q3))
                rings.append(ring)
            b.faces.new(rings[0])
            for i in range(N): b.faces.new((rings[0][i],rings[0][(i+1)%N],rings[1][(i+1)%N],rings[1][i]))
            bmesh.ops.recalc_face_normals(b,faces=b.faces); cap=max(b.faces,key=lambda f:len(f.verts))
            if cap.normal[thin]*side<0: bmesh.ops.reverse_faces(b,faces=b.faces[:])
        uvl=b.loops.layers.uv.new(me.uv_layers.active.name)
        for f in b.faces:
            f.smooth=False
            for l in f.loops: l[uvl].uv=uv0
        nm=bpy.data.meshes.new('p'); b.to_mesh(nm); b.free(); nm.materials.append(m); nm.attributes.new('N0','FLOAT_VECTOR','CORNER'); nm.attributes['N0'].data.foreach_set('vector',np.array([x.vector[:] for x in nm.corner_normals],dtype=np.float32).ravel())
        k.data=nm; k['simple']=1
    for k in parts:
        if k.get('simple'): continue
        n00=tris(k.data); kp=pts(k.data,1500); ref=k.copy(); ref.data=k.data.copy(); s.collection.objects.link(ref); ref.data.normals_split_custom_set([tuple(v.vector) for v in ref.data.attributes['N0'].data]); rt=tree(ref)
        own=sorted(max(v.co[i] for v in k.data.vertices)-min(v.co[i] for v in k.data.vertices) for i in range(3))[1]; SMALL=float(os.environ.get('SMALL','.06'))
        d=k.modifiers.new('d','DECIMATE'); d.use_collapse_triangulate=True; best=1.0
        for rr in (.85,.7,.6,.5,.42,.35,.28,.22,.16,.12,.09,.07,.05,.035,.025):
            d.ratio=rr; e=k.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); e.calc_loop_triangles()
            if len(e.loop_triangles)<2: break
            t2=BVHTree.FromPolygons([v.co[:] for v in e.vertices],[tuple(x.vertices) for x in e.loop_triangles],epsilon=0)
            m1=max(t2.find_nearest(Vector(x))[3] for x in kp); mid=[sum((e.vertices[i].co for i in x.vertices),Vector())/3 for x in e.loop_triangles]; m2=max(rt.find_nearest(x)[3] for x in mid)
            if max(m1,m2)>min(tol,own*SMALL): break
            best=rr
        d.ratio=best; flat=n.startswith('car-') and n00<=50
        print('PART',n,n00,'->',best,'size',[round((max(v.co[i] for v in k.data.vertices)-min(v.co[i] for v in k.data.vertices))/LL0*100,1) for i in range(3)],flush=True)
        dt=k.modifiers.new('n','DATA_TRANSFER'); dt.object=ref; dt.use_loop_data=True; dt.data_types_loops={'CUSTOM_NORMAL'}; dt.loop_mapping='NEAREST_POLYNOR'
        bpy.context.view_layer.objects.active=k
        if flat: k.modifiers.remove(dt)
        for w4 in ('d',) if flat else ('d','n'):
            bpy.ops.object.select_all(action='DESELECT'); k.select_set(True); bpy.ops.object.modifier_apply(modifier=w4)
        bpy.data.objects.remove(ref)
        if flat: k.data.normals_split_custom_set([tuple(f.normal) for f in k.data.polygons for _ in f.loop_indices])
    bpy.ops.object.select_all(action='DESELECT')
    for k in parts: k.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    if len(parts)>1: bpy.ops.object.join()
    q=bpy.context.view_layer.objects.active; print(n,'pieces',len(parts),'never seen',nd,flush=True)
    n1=tris(q.data); tr=tree(q); ds=np.array([tr.find_nearest(Vector(x))[3] for x in p]); p2=pts(q.data); d2=np.array([src.find_nearest(Vector(x))[3] for x in p2]); LL=max((max(v.co[i] for v in o.data.vertices)-min(v.co[i] for v in o.data.vertices)) for i in range(3))
    o.hide_render=True
    render(q,f'{OUT}/{n}-new.png',2.2); render(q,f'{OUT}/{n}-newfar.png',6)
    q.data.attributes.remove(q.data.attributes['N0'])
    bpy.ops.object.select_all(action='DESELECT'); q.select_set(True)
    bpy.ops.export_scene.fbx(filepath=f'{OUT}/{n}.fbx',use_selection=True,mesh_smooth_type='OFF',add_leaf_bones=False,bake_anim=False)
    # holes: from 14 sides, pixels where the first thing met is a back face (nothing should be), old and new
    def holes(ob):
        me=ob.data; me.calc_loop_triangles(); V=[v.co[:] for v in me.vertices]; t=BVHTree.FromPolygons(V,[tuple(x.vertices) for x in me.loop_triangles],epsilon=0); N=[x.normal.copy() for x in me.loop_triangles]; bad=tot=0
        A=np.array(V); c=Vector((A.max(0)+A.min(0))/2); R=np.linalg.norm(A.max(0)-A.min(0))/2
        for d in [Vector(x).normalized() for x in ((1,0,.3),(-1,0,.3),(0,1,.3),(0,-1,.3),(1,1,.5),(1,-1,.5),(-1,1,.5),(-1,-1,.5),(.3,0,1),(-.3,.2,1),(1,.4,.1),(-1,.4,.1),(.4,1,.1),(.4,-1,.1))]:
            d=(o.matrix_world.to_3x3().inverted()@d).normalized(); u=d.orthogonal().normalized(); v2=d.cross(u)
            for i in range(110):
                for j in range(110):
                    h=t.ray_cast(c+d*R*2+u*R*(i/55-1)+v2*R*(j/55-1),-d)
                    if h[0] is not None: tot+=1; bad+= N[h[2]].dot(d)<-.01
        return '%d of %d'%(bad,tot)
    print(n,'holes old',holes(o),'new',holes(q),flush=True)
    print('SLIM',n,n0,'->',n1,'off by, percent of length: 98th %.2f most %.2f | new outside old %.2f'%(np.percentile(ds,98)/LL*100,ds.max()/LL*100,d2.max()/LL*100),flush=True)
    q.hide_render=True
