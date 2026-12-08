"""Round three. Keep the signed-off stations, wing steps and lower surfaces.
The upper shoulders, ridge and tail now have independent heights.
"""
from structure import nose,rails,wing
# Part: top height, upper width, stripe width. The first few shoulders step
# inwards above the original flat belly. The deck square sits one step lower.
profile={3:(15.5,16,14),4:(22.5,22,19),5:(30,30,23),6:(37.5,41,26),
         7:(48,53,28),8:(48,53,28),9:(59,64,28)}
def pieces(ids):
 out=[]
 def add(i,c,boxes):
  if i in ids:out.append((i,c,boxes))
 hull=[]
 for a,b,w,_,_,i in nose[1:]:
  if i==1:
   hull.append((a,b,-w/2,w/2,0,33.5))
   if a==337:hull.append((a,b,-32,32,33.5,54.5))
  else:
   h,u,t=profile[i]
   shoulder={3:6,4:9,5:13,6:16,7:21,8:21,9:33.5}[i]
   hull.extend([(a,b,-w/2,w/2,0,shoulder),(a,b,-u/2,u/2,shoulder,h-.6)])
 # Preserve the original lamp seats and their coloured downward faces.
 for k in (-24,24):hull.append((432,436,k-7.5,k+7.5,10.5,25.5))
 add(1,'navy',hull)
 add(2,'cyan',[(0,24,-7.5,7.5,0,3),(0,24,-5,5,3,10.5),(24,26,-5,5,1,7)])
 prev=10.5
 for i,(h,u,t) in profile.items():
  bands=[r for r in nose if r[-1]==i];a=bands[0][0];b=bands[-1][1]
  add(i,'lime' if i==8 else 'cyan',[(a-.14,b-.14,-t/2,t/2,min(h-4,prev-.5),h)])
  prev=h
 add(10,'lime',[(344.5,371.5,-13.5,13.5,50.6,55.05)])
 for k in [-1,1]:
  def box(a,b,l,r,z,h):return (a,b,*sorted((k*l,k*r)),z,h)
  bands=[]
  edges=list(zip(wing,wing[1:]+wing[:1]))
  cuts=sorted({61}|set(o for o,x in wing))
  for l,r in zip(cuts,cuts[1:]):
   if l>=189:continue
   a,b=sorted(x for (u,x),(v,y) in edges if min(u,v)<(l+r)/2<max(u,v))
   bands.append(box(a,b,l,r,16,40.5))
  add(11,'pink',bands)
  add(12,'tip',[box(344,370,186,209,23,40.44)])
  add(13,'lime',[box(282,313,53,84,36.5,40.95)])
  # Keep the flat lower rail surface. The top walks down toward the viewer.
  steps=[(a,b,h,i) for (a,b,_,i),h in zip(rails,[75,61,49])]
  # Recess the end wall above the original lower face so the lights sit
  # flush at station 480 without adding even a sliver to the underside.
  add(14,'navy',[box(a,b if i!=17 else 479.85,16,32,31,h-2) for a,b,h,i in steps]+
      [box(479.85,480,16,32,31,31.3)])
  for a,b,h,i in steps:add(i,'cyan',[box(a+.04,b-(.2 if i==17 else .04),16.04,31.96,h-3,h)])
  add(21,'lime',[box(282.5,312.5,53.5,83.5,15.3,20)])
 for i,y,c in [(18,-24,'lime'),(20,24,'tip')]:
  add(i,c,[(477,480,y-6,y+6,31.5,43.5)])
 add(19,'cyan',[(448,453,-7.5,7.5,10.5,25.5)])
 for i,a,b,c in [(22,110,240,'cyan'),(23,240,292,'lime'),(24,292,421,'cyan')]:
  add(i,c,[(a,b-.01,-7,7,-.7,4)])
 return out
