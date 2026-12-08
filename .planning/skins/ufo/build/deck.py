"""Folded hull in drawing units. Cross sections run from nose to tail."""
def build(loft,panel):
 # Broad planar deck, bevel, dark seam and green return underneath.
 stations=[(26,4,4,-2),(128,21,20,-10),(176,31,26,-14),(215,34,26,-14),(270,31,26,-12),(365,29,26,-7),(419,27,23,0),(438,26,22,3)]
 rows=[[(0,0,0)]]
 for x,w,h,l in stations:
  a=(h-l)
  rows.append([(x,w*y,h-a*t) for y,t in [(-.8,0),(.8,0),(1,.39),(.94,.6),(.51,1),(-.51,1),(-.94,.6),(-1,.39)]])
 loft(1,'Folded deck',rows,['steel','silver','wall','forest','steel','forest','wall','silver'])
 def strip(i,n,s,rows,colors):
  loft(i,n,[[(x,s*y,z) for y,z in [(a,h),(m,k),(b,g),(b,g-t),(a,h-t)]] for x,a,m,b,h,k,g,t in rows],colors)
 for s in [-1,1]:
  strip(2,'Blade',s,[(5,.1,.45,.74,.72,.86,.39,.35),(128,1,14,21,20.1,21,11,4),(176,1,24,31,26.1,27,12,5),(203,2,26,33,26.1,27,12,5)],['silver','steel','wall','steel','steel'])
  strip(4,'Jade spear',s,[(33,2,2.2,2.4,5.6,5.7,5.6,1),(128,4,9,13,21.1,21.3,21.2,2),(161,5,11,17,25.7,25.9,25.8,2)],['forest','jade','pine','pine','pine'])
  # A triangular shoulder bridges deck and wing.
  strip(30,'Shoulder',s,[(143,18,20,23,23,23.5,14,4),(198,22,34,45,27,23,4,8),(241,23,31,39,27,23,10,8),(281,23,26,29,26,24,17,5)],['pearl','steel','wall','forest','steel'])
  # Outer and inner lips stand above the luminous floor.
  strip(8,'Raised rail',s,[(222,21,24,29,27,29,21,6),(267,16,22,30,31,32,17,7),(365,16,21,29,31,32,17,7),(419,16,21,27.4,28,29,15,7),(438,16,20,26.4,27,28,14,8),(478,12,14,16,21,22,15,10)],['silver','steel','wall','steel','steel'])
  strip(31,'Inner bevel',s,[(239,2,6,17,27,29,27,5),(267,3,6,10,28,32,31,7),(365,3,6,10,28,32,31,7),(419,3,6,10,25,29,28,7),(438,3,6,10,24,28,27,7),(477,1,4,6,19,22,21,12)],['steel','pearl','wall','steel','forest'])
  strip(9,'Recessed light',s,[(242,18,19,20,26.3,26.6,26.3,2),(267,10,13,16,29.2,30,29.2,4),(365,10,13,16,29.2,30,29.2,4),(419,10,13,16,26.2,27,26.2,4),(437,10,13,16,25.2,26,25.2,4)],['jade','light','pine','pine','pine'])
  # Split end. The gaps between the three prongs are open to the sky.
  strip(11,'Slot light',s,[(436,9,13,17,25,25.7,25,6),(450,9,12,16,23,23.7,23,5),(464,10,10.6,11,19,20,19,4)],['jade','light','forest','steel','wall'])
  panel(32,'Ventral jade',1,[(83,2,3),(128,3,9),(176,5,14),(215,6,16),(270,6,14),(365,6,12),(419,9,10)],['jade','forest'],1.1,-1,s,3)
  panel(33,'Belly chine',1,[(161,13,17),(215,16,29),(270,15,27),(365,12,26),(419,11,19),(436,11,13)],['silver','steel'],2,-1,s,4)
 panel(5,'Ventral blade',1,[(14,-.4,.4),(128,-3,3),(215,-6,6),(365,-5,5),(437,-1,1)],['silver','steel'],3,-1,sink=4)
 panel(3,'Central blade',1,[(4,-.1,.1),(128,-4,4),(161,-5,5)],['pearl','silver'],2)
 loft(10,'Centre tine',[[(x,-w,h),(x,w,h),(x,w,l),(x,-w,l)] for x,w,h,l in [(417,10,22,6),(438,10,21,4),(477,6,18,9)]],['forest','wall','silver','wall'])
 # Six corners on the collar. Long facets run continuously along the stone.
 loft(6,'Hexagonal bezel',[[(x,0,h)] if not w else [(x,-w,h),(x,0,h+1),(x,w,h),(x,w,l),(x,-w,l)] for x,w,h,l in [(129,0,22,0),(180,27,29,19),(230,27,29,19),(273,0,27,0)]],['pearl','silver','steel','steel','steel'])
 rows=[]
 for x,w,h,l in [(144,0,26,0),(183,22,39,28),(205,22,42,28),(225,22,41,28),(261,0,29,0)]:
  rows.append([(x,0,h)] if not w else [(x,-w,l),(x-7,-w*.55,h-4),(x+5,0,h),(x-4,w*.55,h-4),(x,w,l),(x,0,24)])
 loft(7,'Cut emerald',rows,['glass','glint','gem','pine','pine','pine'])
