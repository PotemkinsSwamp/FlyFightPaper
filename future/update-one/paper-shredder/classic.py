"""Use Blender's FBX importer to collect the shipped Classic Dart pieces."""
from pathlib import Path
import bpy, bmesh, json, math

here=Path(__file__).resolve().parent
out=here.parents[3]/'Vault'/'Shredder'
out.mkdir(parents=True,exist_ok=True)
planes=here.parents[2]/'assets/models/planes'
parts={}
centers={}
for source in ('classic/parts.json','halves.json'):
    for row in json.loads((planes/source).read_text())['exports']:
        centers[row['object']]=row['bbox_center']
for path in sorted((planes/'skin-sheet').glob('*.fbx')):
    if path.stem.split('-')[0] not in ('nose','wings','body','tail'):continue
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(path))
    obj,=[o for o in bpy.context.scene.objects if o.type=='MESH']
    m=obj.data
    # Preserve the original profile. Drop coplanar seams, then add bend
    # lines only where the long wing and body panels pass through the nip.
    bm=bmesh.new()
    bm.from_mesh(m)
    bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.0000005)
    bmesh.ops.dissolve_limit(bm,angle_limit=math.radians(9),verts=list(bm.verts),edges=list(bm.edges))
    if path.stem.startswith('wings-paper'):
        for fraction in [-.020,0,.020]:
            bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
                plane_co=(0,fraction,0),plane_no=(0,1,0),dist=.0000002)
    bm.to_mesh(m)
    bm.free()
    m.calc_loop_triangles()
    verts=[]
    for v in m.vertices:
        p=obj.matrix_world@v.co
        verts.append([round(a,6) for a in (p.x,p.z,-p.y)])
    origin=[(max(v)+min(v))*.5 for v in zip(*verts)]
    verts=[[round((p[i]-origin[i])*100+centers[path.stem][i],6) for i in range(3)] for p in verts]
    print(path.stem,len(verts),len(m.loop_triangles))
    parts[path.stem]={'points':verts,'faces':[list(t.vertices) for t in m.loop_triangles]}
(out/'classic.json').write_text(json.dumps(parts))
