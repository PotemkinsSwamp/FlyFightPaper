"""Pirate-compatible measurement cards. Pending Alan's first review.
Run from repository root, then run sheet_tools.py map on piece-map.json.
"""
from traced import *
P=[]
modules={k:dict(pieces=[],views=v.split()) for k,v in {
 'hull':'top side bottom front three_quarter','canopy':'top side front back three_quarter',
 'spine':'top side back three_quarter','crescent':'top bottom front back three_quarter',
 'lamps':'top bottom front back three_quarter','rear':'back side bottom three_quarter'}.items()}
def pair(x,d,base=50):return [[base+x,637-d],[base+x,637+d]]
def ends(d,y):return [[838-d,y],[838+d,y]]
def add(group,name,parent,n,size,trace,finish,t=(),s=(),f=(),b=(),u=(),q=(),count='top',why='',kind='plate'):
 def marks(a):return [] if not a else list(a) if isinstance(a[0],list) else [list(a)]
 i=len(P)+1;m=dict(zip(CROPS,map(marks,[t,s,f,b,u,q])))
 size=sorted([round(float(x),2) for x in size],reverse=True)
 p=dict(id=i,name=name,kind=kind,count=n,marks=m,size=size,stud_size=[round(x*16.8/L,3) for x in size],
        trace=trace,finish=finish,note=why,count_in=[count] if count else [],
        hidden={v:why or 'Hidden by the opposite surface or edge-on.' for v in CROPS if not m[v]})
 if parent:p.update(parent=parent,of_parent=round(size[0]/P[parent-1]['size'][0],4))
 if count:assert len(m[count])==n,(name,count)
 P.append(p);modules[group]['pieces'].append(i);return i
h=add('hull','Faceted green hull',None,1,[478,88*W,53],'WIDTH, ROOF, KEEL. Diamond section. Face closes around the rear outlet.','deep emerald with silver shoulders',
 (409,665),(192,264),(838,271),(838,644),(1390,618),(1426,215),kind='body')
add('hull','Silver nose cheek',h,2,[193,30,6],'From point to x193. Outside follows WIDTH. Inside follows NOSE and RIM. Side green inset stays visible.','silver',
 pair(139,24),(161,247),ends(27,243),(),(),[[1224,298],[1285,288]])
add('hull','Centre nose ridge',h,1,[157,11,6],'Tapers from x0 to width 11 at x125. Fork joins bezel at x149.','silver',
 (159,637),(139,242),(838,258),(),(),(1211,322))
add('hull','Green nose inlay',h,2,[110,12*W,4],'NOSE mirrored across centre. Set into shoulders.','emerald',
 pair(116,10),(164,240),ends(14,251),(),(),[[1223,296],[1253,302]])
add('hull','Belly keel plate',h,1,[476,52*W,6],'BELLY over KEEL. Raised centre fold. Close last 28 if round outlet wins.','silver',
 u=(1420,638),count='bottom',why='On underside. Side edge merges into keel.')
rim=add('canopy','Canopy rim',h,1,[155,72*W,8],'RIM outside, GLASS opening. Two joined bevels.','silver',
 (234,608),(272,235),(809,227),(866,603),(),(1281,237))
add('canopy','Faceted cockpit',rim,1,[120,52*W,23],'GLASS and DOME. Ridge peaks near x220. Triangular green facets, base sunk 3.','gem',
 (254,637),(275,220),(838,220),(838,594),(),(1307,245))
rail=add('spine','Long silver side plate',h,2,[239,36,8],'x239 to 478. Follow WIDTH outside, SPINE inside. Recess channel and leaf. Remain flush at rear.','silver',
 pair(330,30),(392,243),ends(36,232),ends(28,619),(),[[1384,197],[1421,218]])
add('spine','Long luminous inset',rail,2,[120,8,4],'CHANNEL, mirror. Slender visible face between silver lips.','lime',
 pair(322,20),(377,234),(),ends(14,622),(),[[1387,204],[1427,211]])
add('spine','Central green groove',h,1,[158,9,4],'SPINE. Runs aft from glass and narrows to a point.','deep emerald',
 (400,637),q=(1418,201))
add('spine','Rear leaf trim',rail,2,[76,14,6],'TIP expanded by 2 each side, taper to rear point. Raised lip as in approved art.','silver',
 pair(430,27),(496,233),(),ends(29,631),(),[[1480,162],[1510,180]])
add('spine','Rear leaf light',rail,2,[67,10,4],'TIP. Short inset within trim.','lime',
 pair(438,20),(499,239),(),(),(),[[1495,159],[1529,174]])
wing=add('crescent','Rounded saucer half',h,2,[268,164,32],'OUT sets the footprint. SPAN_PROFILE and CHORD_PROFILE set the new saucer section, including plates. Keep the thin lip except at four local fairings.','emerald upper shoulder, graphite outer wall',
 pair(260,92),(365,283),ends(130,272),ends(130,650),pair(295,65,1112),[[1253,197],[1514,288]])
for lower in (False,True):
 face='Lower' if lower else 'Upper';view='bottom' if lower else 'top'
 add('crescent',face+' silver crescent',wing,2,[213,59,6],'BAND columns 2 to 4, crease at 3. Conform to saucer. Fold along crease.','silver',
  () if lower else pair(286,77),() if lower else (360,249),() if lower else ends(126,238),() if lower else ends(126,616),
  pair(286,77,1112) if lower else (),() if lower else [[1306,165],[1496,266]],view,
  'Underside faces away from upper views.' if lower else 'Lower face has its own plate.')
 add('crescent',face+' fine lime arc',wing,2,[240,1.6,2.4],'BAND column 1. Narrow inset following the same curved surface. Expose about 1. Seat remainder.','lime',
  t=() if lower else pair(256,100),u=pair(256,100,1112) if lower else (),q=() if lower else [[1270,177],[1518,284]],count=view,
  why='Hairline edge disappears at grazing angles. Match the visible width in the top view.')
 for j,(a,b,w) in enumerate(LAMPS):
  x,y=np.mean([a,b],axis=0);length=np.hypot(b[0]-a[0],W*(b[1]-a[1]))
  add('lamps',face+' light '+str(j+1),wing,2,[length,w,3.4],f'LAMPS row {j+1}. Follow local tangent. Shallow solid with white centre and soft green edge.','bright',
   () if lower else pair(round(x),round(y)),() if lower else ([270,334,412,482][j],262),
   () if lower else ends([93,144,179,201][j],[258,257,254,250][j]),
   () if lower else ends([93,144,179,201][j],[636,634,631,626][j]),
   pair(round(x),round(y),1112) if lower else (),
   () if lower else [[[1272,211],[1409,288]],[[1251,181],[1476,298]],[[1246,150],[1545,291]],[[1258,121],[1604,279]]][j],view,
   'Bottom lights are on the opposite face. The side shows one wing hiding its twin. The front and rear compress the outer pair.')
for d in SOCKETS:
 x,_,z,thick=socket(d)
 add('crescent',('Inner' if d==82 else 'Outer')+' socket rim',wing,2,[RIM_DIAMETER,RIM_DIAMETER,4],
     f'Proposed at x{x}, offset +/-{d}, height {z}. Maximum section behind lip {thick}. Proposed local fairing, rim {RIM_DIAMETER}, opening {OPENING}. Empty seat stays dark.','silver',
     count=None,why='Requested addition absent from the measuring sheet. See the front diagram. The separate dome is excluded.')
ring=add('rear','Round outlet surround',h,1,[28,28,7],'Proposed closed silver ring on centre of rear face at x478, z11. Sink the front into the hull.','silver',
 count=None,why='Proposal replaces the fork. The sheet has no circular outlet.')
add('rear','Green outlet face',ring,1,[20,20,4],'Centred inside outlet. Static green disc only.','lime',
 count=None,why='Proposal based on the approved glow. No trail.')
# Orthographic approximation for the common view checker. Keep perspective fit separately.
R=np.asarray(ANGLE['rotation']);C=np.asarray(ANGLE['at']);r,u,z=R.T
p=-C@R;k=ANGLE['f']/(-p[2])
cams=dict(top=dict(at=[50,637],px=L),bottom=dict(at=[1112,637],px=474),
 side=dict(at=[26,263],px=526),front=dict(at=[838,263],px=L/H),
 back=dict(at=[838,640],px=L/H,right=[0,1,0],up=[0,0,1]),
 three_quarter=dict(at=[836+k*p[0],470.5-k*p[1]],px=k,right=r.tolist(),up=u.tolist()))
exceptions=[]
for v,box,governs,why in [
 ('side',[211,248,554,296],'top','The side puts the wing point level with the tail end. Above and below the point stops 61 short. Keep that overhang.'),
 ('front',[814,268,862,305],'side','The front draws the nose below the wing belly. Side shows the nose midway up the hull. Keep the straight spear.'),
 ('bottom',[1556,619,1589,656],'approved art','A 28 deep notch conflicts with the continuous top and centred green glow. Propose closing it.'),
 ('back',[802,628,875,655],'approved art','Rear shows a rectangular split. Propose one round centre outlet.'),
 ('side',[529,233,554,268],'approved art','The missing rear middle conflicts with the single joined end. No fins.'),
 ('top',[232,440,470,835],'front','The raw span is 388 for length 478. Scale transverse readings by 1.071 to meet the requested footprint. Compare on normalized coordinates, never omit the entire wing from scoring.')]:
 exceptions.append(dict(view=v,box=box,governs=governs,why=why))
scale_note=exceptions.pop()
data=dict(sheet=SHEET.relative_to(ROOT).as_posix(),out=HERE.relative_to(ROOT).as_posix(),zoom=3,crops=CROPS,
 cameras=cams,perspective=dict(design=DESIGN,sheet=ANGLE),modules=modules,pieces=P,exceptions=exceptions,
 scale_note=scale_note,questions=['Pending Alan. See wing-sections.png, numbered-sheet.png, dimensions.png and notes.md.'],length_px=L,span_profile=SPAN_PROFILE,chord_profile=CHORD_PROFILE)
(HERE/'piece-map.json').write_text(json.dumps(data,indent=1)+'\n')
print(len(P),'types',sum(p['count'] for p in P),'solids')
