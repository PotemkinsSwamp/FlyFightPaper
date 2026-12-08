"""Separate decorative glass inserts for review. Keep the hull export independent."""
import bpy,math
def lights(sc,spec,obj):
 group=bpy.data.collections.new('Four green lenses');sc.collection.children.link(group)
 mat=bpy.data.materials.new('Luminous green glass');mat.use_nodes=True
 nt=mat.node_tree;bs=nt.nodes.get('Principled BSDF')
 bs.inputs['Base Color'].default_value=(0,.6,.015,1)
 bs.inputs['Emission Strength'].default_value=4
 mix=nt.nodes.new('ShaderNodeValToRGB');r=mix.color_ramp
 r.elements[0].color=(0,.12,.002,1);r.elements[1].color=(.65,1,.72,1)
 r.elements.new(.8).color=(.002,1,.007,1)
 layer=nt.nodes.new('ShaderNodeLayerWeight');inv=nt.nodes.new('ShaderNodeMath');inv.operation='SUBTRACT';inv.inputs[0].default_value=1
 attr=nt.nodes.new('ShaderNodeAttribute');attr.attribute_name='Radius';nt.links.new(attr.outputs['Fac'],mix.inputs[0]);nt.links.new(mix.outputs[0],bs.inputs['Emission Color'])
 for i,(x,y,z) in enumerate(spec['mounts']):
  slope=(.45 if abs(y)<100 else .81)*(1 if y>0 else -1)
  v=[];faces=[];brightness=[]
  for dx,rad in [(.08,0),(.32,2.4),(.91,4.2),(2,5.53),(2.72,5.53),(2.75,0)]:
   cur=[]
   for j in range(14 if rad else 1):
    brightness.append(max(0,1-(rad/6)**2));t=j*math.pi/7;dy=rad*math.sin(t);cur.append(len(v));v.append(((dx+slope*dy)/478,dy/478,rad*math.cos(t)/478))
   if len(v)>1:
    for j in range(14):
     f=list(dict.fromkeys([prev[j%len(prev)],prev[(j+1)%len(prev)],cur[(j+1)%len(cur)],cur[j%len(cur)]]));faces.append(f[::-1])
   prev=cur
  me=bpy.data.meshes.new('Lens');me.from_pydata(v,[],faces);me.materials.append(mat)
  field=me.attributes.new('Radius','FLOAT','POINT');field.data.foreach_set('value',brightness)
  for f in me.polygons:f.use_smooth=True
  o=bpy.data.objects.new('Green lens '+str(i+1),me);group.objects.link(o);o.location=(x/478,y/478,z/478)
  light=bpy.data.lights.new('Green spill','POINT');light.color=(.01,1,.04);light.energy=.045;light.shadow_soft_size=.009
  lamp=bpy.data.objects.new('Glow',light);group.objects.link(lamp);lamp.location=((x-3)/478,y/478,z/478)
 tree=bpy.data.node_groups.new('Lens glow','CompositorNodeTree');sc.compositing_node_group=tree
 tree.interface.new_socket(name='Image',in_out='OUTPUT',socket_type='NodeSocketColor')
 a=tree.nodes.new('CompositorNodeRLayers');g=tree.nodes.new('CompositorNodeGlare');g.inputs['Type'].default_value='Fog Glow';g.inputs['Quality'].default_value='High'
 for n,val in [('Threshold',1.2),('Size',.42),('Strength',1.25)]:
  if g.inputs.get(n):g.inputs[n].default_value=val
 b=tree.nodes.new('NodeGroupOutput');tree.links.new(a.outputs[0],g.inputs[0]);tree.links.new(g.outputs[0],b.inputs[0])
