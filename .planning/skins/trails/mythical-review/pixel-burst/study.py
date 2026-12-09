"""Blender still study using the live preview emitter and the original Pixel Invader."""
from pathlib import Path
import sys, runpy, math
import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector
D = Path(__file__).resolve().parent
ROOT = D.parents[4]
ART = ROOT/'tools/art'
sys.path.insert(0,str(ART))
import trail_mythical as trails
import trail_pixel


def study(scene, rig, tail, spec, name, out, stills, fps, life, normal, boost, frame_at, growth, aim, look, lin):
    for ob in list(scene.objects):
        if ob.type=='MESH' and ob.parent != rig:
            bpy.data.objects.remove(ob,do_unlink=True)
    cam=scene.camera
    scene.render.resolution_x,scene.render.resolution_y=1672,941
    scene.render.resolution_percentage=100
    scene.render.image_settings.file_format='PNG'
    scene.render.film_transparent=False
    cam.data.type='ORTHO'
    cam.data.sensor_fit='HORIZONTAL'
    cam.data.ortho_scale=26.2
    sky=scene.world.node_tree.nodes['Background']
    sky.inputs[0].default_value=lin((142,203,255))
    sky.inputs[1].default_value=1
    trail_pixel.bloom(scene)
    pool=trails.Pool(scene,spec['pieces'],look,lin,set(rig.children))
    rotation=Vector((.075,-1,.31)).to_track_quat('Z','Y') @ Quaternion((0,0,1),.115)
    right,up,back=[rotation @ Vector(v) for v in ((1,0,0),(0,1,0),(0,0,1))]
    centre=tail-right*(938-836)/64+up*(315-470.5)/64
    cam.matrix_world=Matrix.Translation(centre+back*180) @ rotation.to_matrix().to_4x4()
    # A banked path seen almost end on. Preserve 105 studs of actual travel.
    # Integrate depth from the two projected velocities at constant speed.
    ages=np.linspace(0,1,1201)
    keys=[0,.07,.17,.27,.37,.47,.57,.67,.8,.92,1]
    x=np.interp(ages,keys,[938,925,890,849,789,731,663,583,469,385,368])
    y=np.interp(ages,keys,[315,370,428,487,533,570,606,646,700,756,802])
    dx,dy=[(a-a[0])/64 for a in (x,y)]
    dz=np.r_[0,np.cumsum(np.sqrt((normal/1200)**2-np.diff(dx)**2-np.diff(dy)**2))]
    t=.369
    def past(when):
        age=t-when
        u,v,w=[float(np.interp(age,ages,a)) for a in (dx,dy,dz)]
        return tail+right*u-up*v+back*w,Vector((1,0,0)),Vector((0,0,1)),1
    pool.pose(t,past,rotation,lin)
    # Verify the two splits independently of occlusion in the picture.
    counts=[len(list(trail_pixel.split(tail, right, up, age, 1, None, 2)))
            for age in (.2,.4,.7,1)]
    assert counts == [1,4,16,0], counts
    print('Trail objects',len(pool.objects),'split counts',counts,flush=True)
    scene.render.filepath='//rear.png'
    # Keep the saved review self-contained and open on the camera composition.
    bpy.data.orphans_purge(do_recursive=True)
    for area in bpy.context.screen.areas:
        if area.type == 'VIEW_3D':
            space=area.spaces.active
            space.region_3d.view_perspective='CAMERA'
            space.overlay.show_overlays=False
            space.shading.color_type='OBJECT'
            space.shading.light='FLAT'
    bpy.ops.wm.save_as_mainfile(filepath=str(D/'pixel-burst.blend'),compress=True)
    trails.render(scene,D/'rear.png')
    mid=(past(t-1)[0]+Vector((0,8,0)))/2
    aim(mid+Vector((160,0,12)),mid,40)
    q=cam.matrix_world.to_quaternion()
    delta=q.inverted() @ (Vector((0,8,0))-past(t-1)[0])
    q=q @ Quaternion((0,0,1),math.atan2(delta.y,delta.x))
    cam.matrix_world=Matrix.Translation(cam.location.copy()) @ q.to_matrix().to_4x4()
    pool.pose(t,past,q,lin)
    cam.data.ortho_scale=128
    scene.render.resolution_x,scene.render.resolution_y=2000,350
    trails.render(scene,D/'side.png')


if '--check' in sys.argv:
    # Use the normal flight path. Save four colour stills and measure every
    # close chase pose with the preview tool's unchanged two-mask check.
    original=trails.render
    def selected(scene,path,measure=False):
        if measure:
            return original(scene,path,True)
        if path.stem.endswith(('020','060','192','269')):
            return original(scene,D/path.name)
    trails.render=selected
    sys.argv=['blender','--','pixel_burst','20','60']+list(map(str,range(192,288)))
else:
    trails.preview=study
    sys.argv=['blender','--','pixel_burst']
runpy.run_path(str(ART/'trail_preview.py'),run_name='__main__')
