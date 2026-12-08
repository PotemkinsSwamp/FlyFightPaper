"""Folded hull in drawing units. Cross sections run from nose to tail."""
def build(loft,panel):
 # Broad planar deck, bevel, dark seam and green return underneath.
 stations=[(30,6.6,4.5,-3),(136,30,20.4,-14),(190,42,28.5,-20),(221,43,29,-20),(270,39,29,-17),(365,33,27,-11),(419,28,23,-2),(438,26,22,3)]
 rows=[[(0,0,0)]]
 for x,w,h,l in stations:
  a=(h-l)
  rows.append([(x,w*y,h-a*t) for y,t in [(-.8,0),(.8,0),(1,.39),(.94,.6),(.51,1),(-.51,1),(-.94,.6),(-1,.39)]])
 loft(1,'Folded deck',rows,['steel','silver','wall','forest','steel','forest','wall','silver'])
 def strip(i,n,s,rows,colors):
  loft(i,n,[[(x,s*y,z) for y,z in [(a,h),(m,k),(b,g),(b,g-t),(a,h-t)]] for x,a,m,b,h,k,g,t in rows],colors)
 for s in [-1,1]:
  strip(2,'Blade',s,[(4,.1,.72,.88,.6,.67,.13,.45),(136,1,24,30,20.5,22.5,7,6),(190,1,34,42,29,31,10,8),(208,1,34,43,29,31,10,8)],['silver','steel','wall','steel','steel'])
  strip(4,'Jade spear',s,[(35,2,2.12,2.24,5.6,5.7,5.6,1),(132,4,11,18,20.5,21.4,21.4,3),(165,5,14,23,25.7,26.7,26.7,4)],['forest','jade','pine','pine','pine'])
  strip(30,'Shoulder',s,[(143,23,27,31,23,24,11,5),(193,28,39,51,34,30,7,12),(229,29,37,45,34,30,12,12),(281,29,34,38,32,31,16,9)],['pearl','silver','steel','forest','steel'])
  # The diagonal ends of the two plate runs expose a narrow seam.
  # x, outside width, deck height, slot centre, half opening, end skew.
  front=[(224,42,34,24,0,0),(240,41.5,35,27,.1,0),(254,40.5,35,25.5,3,0),(270,39,35,24,4.2,0),(290,38,35,22.5,4.8,0),(312,36,35,20.5,5,0),(330,34,34,19,3.7,0),(344,33,34,18,.1,0),(354,33,34,18,0,.39)]
  rear=[(356,33,33,18,0,.39),(397,31,32,17,.1,0),(412,29,31,15.4,4.1,0),(436,26.5,28,13,4,0)]
  for rearward,run in enumerate([front,rear]):
   inner=[];outer=[];floor=[]
   for x,w,h,c,r,k in run:
    def pt(y,z):return (x+k*(y-18),s*y,z)
    a=c-max(.035,r);b=c+max(.035,r);z=h-2.85
    inner.append([pt(4,h-1),pt(8,h+.45),pt(a,h),pt(a+.9,z-1),pt(4,h-10)])
    outer.append([pt(b,h),pt(w-5,h+.4),pt(w,h-14),pt(w-2,h-21),pt(b-.9,z-2)])
    if r:
     floor.append([pt(a-.4,z),pt(c,z+.5),pt(b+.4,z),pt(c,z-5)])
   if rearward:
    # Original round 2 fork sections from the split to the three tips.
    for x,a,m,b,h,k,g,t in [(438,16,20,26.4,27,28,14,8),(478,12,14,16,21,22,15,10)]:
     outer.append([(x,s*y,z) for y,z in [(a,h),(m,k),(b,g),(b,g-t),(a,h-t)]])
    for x,a,m,b,h,k,g,t in [(438,3,6,10,24,28,27,7),(477,1,4,6,19,22,21,12)]:
     inner.append([(x,s*y,z) for y,z in [(a,h),(m,k),(b,g),(b,g-t),(a,h-t)]])
    # Blend into the unmodified pointed green end.
    floor.pop()
    for x,a,m,b,h,k,g,t in [(436,9,13,17,25,25.7,25,6),(450,9,12,16,23,23.7,23,5),(464,10,10.6,11,19,20,19,4)]:
     floor.append([(x,s*y,z) for y,z in [(a,h),(m,k),(b,g),(b,g-t),(a,h-t)]])
    floor[:2]=[r[:3]+[(r[2][0],r[2][1],r[3][2]),(r[0][0],r[0][1],r[3][2])] for r in floor[:2]]
   loft(31,'Inner silver plate',inner,['silver','pearl','wall','steel','forest'])
   loft(8,'Outer silver plate',outer,['pearl','steel','steel','steel','wall'])
   loft(11 if rearward else 9,'Short leaf' if rearward else 'Long leaf',floor,['jade','light','forest','steel','wall'])
  panel(32,'Ventral jade',1,[(83,2,3),(128,3,9),(176,5,14),(215,6,16),(270,6,14),(365,6,12),(419,9,10)],['jade','forest'],1.1,-1,s,3)
  panel(33,'Belly chine',1,[(161,13,17),(215,16,29),(270,15,27),(365,12,26),(419,11,19),(436,11,13)],['silver','steel'],2,-1,s,4)
 panel(5,'Ventral blade',1,[(14,-.4,.4),(128,-3,3),(215,-6,6),(365,-5,5),(437,-1,1)],['silver','steel'],3,-1,sink=4)
 panel(3,'Central blade',1,[(4,-.1,.1),(136,-5,5),(165,-6,6)],['pearl','silver'],2)
 loft(34,'Inset spine',[[(x,-5,h),(x,5,h),(x,5,h-6),(x,-5,h-6)] for x,h in [(265,30),(365,29),(419,25),(436,23)]],['forest','wall','steel','wall'])
 loft(10,'Centre tine',[[(x,-w,h),(x,w,h),(x,w,l),(x,-w,l)] for x,w,h,l in [(417,10,22,6),(438,10,21,4),(477,6,18,9)]],['forest','wall','silver','wall'])
 # A raised six-sided collar with exposed angled edges.
 loft(6,'Hexagonal collar',[[(x,0,h)] if not w else [(x,-w,h-2),(x,-w+3,h),(x,w-3,h),(x,w,h-2),(x,w-2,l),(x,-w+2,l)] for x,w,h,l in [(122,0,22,0),(176,30.5,37,21),(232,30.5,38,25),(282,0,35.7,0)]],['silver','pearl','silver','steel','steel','steel'])
 rows=[]
 for x,w,h,l in [(130,0,26,0),(151,11.8,40,30.5),(177,26.4,48,36),(204,26.4,52.5,36),(228,26.4,49.5,37),(250,12.6,44.5,37),(270,0,37,0)]:
  rows.append([(x,0,h)] if not w else [(x,-w,l),(x-6,-w*.68,l+.62*(h-l)),(x+5,-w*.3,h-1.1),(x-3,0,h),(x+5,w*.3,h-1.1),(x-6,w*.68,l+.62*(h-l)),(x,w,l),(x,0,28)])
 loft(7,'Cut emerald',rows,['glass','glint','gem','glint','gem','glass','pine','pine'])
