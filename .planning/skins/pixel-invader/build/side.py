"""Render both saved models with identical side and underside cameras."""
import bpy,sys,math
from pathlib import Path
r=Path(sys.argv[sys.argv.index('--')+1])
for folder in [r.parent/'r02',r]:
 bpy.ops.wm.open_mainfile(filepath=str(folder/'model.blend'))
 s=bpy.context.scene;c=s.camera;c.data.type='ORTHO';c.data.ortho_scale=1.08
 for name,at,rot,w,h in [('side',(.5,-3,.071),(math.pi/2,0,0),1872,412),('bottom',(.5,0,-3),(math.pi,0,0),1620,1440)]:
  c.location=at;c.rotation_euler=rot
  if name=='bottom':bpy.data.objects['sun'].rotation_euler=(2.53,0,.52)
  s.render.resolution_x=w;s.render.resolution_y=h;s.render.filepath=str(r/(name+'-'+folder.name+'.png'))
  bpy.ops.render.render(write_still=True)
