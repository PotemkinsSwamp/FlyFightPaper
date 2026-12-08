"""Second build. Keep the signed-off stations, wing steps and lower surfaces.
The upper shoulders, ridge and tail now have independent heights.
"""
from structure import nose,rails,wing
# Part: top height, upper width, stripe width. The first few shoulders step
# inwards above the original flat belly. The deck square sits one step lower.
profile={3:(12,16,14),4:(17,22,19),5:(23,30,23),6:(29,41,26),
         7:(37,53,28),8:(37,53,28),9:(48,64,28)}
def pieces(ids):
 out=[]
 def add(i,c,boxes):
  if i in ids:out.append((i,c,boxes))
 hull=[]
 for a,b,w,_,_,i in nose[1:]:
  if i==1:
   hull.append((a,b,-w/2,w/2,0,32))
   if a==337:hull.append((a,b,-32,32,32,39))
  else:
   h,u,t=profile[i]
   shoulder=min(h-3,32 if i==9 else max(4,round(h*.42)))
   hull.extend([(a,b,-w/2,w/2,0,shoulder),(a,b,-u/2,u/2,shoulder,h-.6)])
 # Preserve the original lamp seats and their coloured downward faces.
 for k in (-24,24):hull.append((432,436,k-7.5,k+7.5,10.5,25.5))
 add(1,'navy',hull)
 add(2,'cyan',[(0,24,-7.5,7.5,0,3),(0,24,-5,5,3,8),(24,26,-5,5,1,7)])
 prev=8
 for i,(h,u,t) in profile.items():
  bands=[r for r in nose if r[-1]==i];a=bands[0][0];b=bands[-1][1]
  add(i,'lime' if i==8 else 'cyan',[(a-.14,b-.14,-t/2,t/2,min(h-4,prev-.5),h)])
  prev=h
 add(10,'lime',[(344.5,371.5,-13.5,13.5,35,39.45)])
 for k in [-1,1]:
  def box(a,b,l,r,z,h):return (a,b,*sorted((k*l,k*r)),z,h)
  bands=[]
  edges=list(zip(wing,wing[1:]+wing[:1]))
  cuts=sorted({61}|set(o for o,x in wing))
  for l,r in zip(cuts,cuts[1:]):
   if l>=189:continue
   a,b=sorted(x for (u,x),(v,y) in edges if min(u,v)<(l+r)/2<max(u,v))
   bands.append(box(a,b,l,r,16,33))
  add(11,'pink',bands)
  add(12,'tip',[box(344,370,186,209,23,32.94)])
  add(13,'lime',[box(282,313,53,84,29,33.45)])
  # Keep the flat lower rail surface. The top walks down toward the viewer.
  steps=[(a,b,h,i) for (a,b,_,i),h in zip(rails,[48,46,44])]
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
