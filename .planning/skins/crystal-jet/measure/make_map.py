"""Measured cards and references. Run from the project root, then sheet_tools.py map."""
from traced import *
im=Image.new('RGB',(1672,1882));im.paste(Image.open(SHEET),(0,0));im.paste(Image.open(ART),(0,941))
im.save(HERE/'references.png')
views={**CROPS,'design':[130,1045,1565,1720],'rear':[1100,1500,1630,1850]}
cards=[];modules={}
def add(group,name,n,size,profile,finish,marks,count='top',parent=1,kind='plate'):
 i=len(cards)+1;seen={}
 for v in views:
  a=marks.get(v,[]);pts=[a] if isinstance(a,tuple) else a
  seen[v]=[[x,y+(941 if v in ('design','rear') else 0)] for x,y in pts]
 assert len(seen[count])==n
 card=dict(id=i,name=name,kind=kind,count=n,size=size,stud_size=[round(16.8*x/L,3) for x in size],
  trace=profile,finish=finish,marks=seen,count_in=[count],note=profile,
  hidden={v:('The sheet replaces the outlet with a point.' if group=='outlet' else 'Overlapped in this projection or no independent boundary in this drawing.') for v in views if not seen[v]})
 if parent:card.update(parent=parent,of_parent=round(size[0]/cards[parent-1]['size'][0],4))
 cards.append(card);m=modules.setdefault(group,dict(pieces=[],views=[]));m['pieces'].append(i)
 for v in seen:
  if seen[v] and v not in m['views']:m['views'].append(v)
add('core','Spear hull',1,[482,100,51],'BODY. Sharp diamond keel, broad side windows of colour. Straight centre line. Narrow rear shoulder meets the blue collar.','sapphire core',
 dict(top=(151,632),side=(158,254),front=(840,264),back=(840,644),bottom=(1375,632),three_quarter=(1287,270),design=(568,509),rear=(1363,628)),parent=None,kind='body')
add('wings','Swept wing',2,[301,122,27],'WING and FACETS. Straight pointed triangle. Diamond root closes to a sharp violet edge. No raised stones.','sapphire wing',
 dict(top=[(351,544),(351,720)],side=(355,261),front=[(729,254),(951,254)],back=[(729,629),(951,629)],bottom=[(1427,544),(1427,720)],three_quarter=[(1256,179),(1478,247)],design=[(429,318),(1107,474)],rear=[(1231,775),(1495,775)]))
for j,(name,size) in enumerate([('First low crystal',[108,42,20]),('Middle low crystal',[108,44,26]),('Long rear crystal',[171,50,33])]):
 add('ridge',name,1,size,'BACK[%d]. Pointed overlapping violet stone, peaked section with a buried foot. Low ridge runs aft. Count inferred from three nested V faces in the rear.'%j,'violet crystal',
  dict(top=[(265,632),(317,631),(407,632)][j],side=[(254,217),(332,211),(418,209)][j],
  front=[(840,219),(840,210),(840,202)][j],three_quarter=[(1346,207),(1399,180),(1462,152)][j],
  design=[(701,328),(810,272),(956,244)][j],rear=[(1363,648),(1363,664),(1363,740)][j]),count='rear')
add('spikes','Backswept side crystal',2,[235,37,32],'SPIKE. Five-sided shoulder buried in the body. Point angles outward and back, ending low. No vertical fin.','violet crystal',
 dict(top=[(435,598),(435,664)],side=(470,235),front=[(793,232),(887,232)],back=[(793,610),(887,610)],bottom=[(1511,598),(1511,664)],three_quarter=[(1500,126),(1540,157)],design=[(1003,193),(1083,274)],rear=[(1311,799),(1415,799)]))
add('outlet','Blue rear collar',1,[52,40,32],'OUTLET. Eight flat faces. Cut the centre back 3 units. Depth estimated. Outer diameter read from the rear.','sapphire rim',dict(rear=(1340,843),design=(1094,231)),count='rear')
add('outlet','Cyan inset',1,[34,28,6],'Octagonal light face seated inside collar. Depth estimated. No hanging crystal or trail.','cyan core',dict(rear=(1363,844)),count='rear',parent=7)
exc=[]
def clash(v,box,governs,why):exc.append(dict(view=v,box=box,governs=governs,why=why))
clash('back',[778,574,902,664],'rear','Back repeats front. Use a blue octagonal collar with a recessed cyan centre.')
clash('top',[387,580,579,684],'rear','Spread the tips to 149 apart instead of 75 after scaling. Flatten the centre end.')
clash('bottom',[1460,578,1656,686],'rear','Keep the underside facets but end them at the collar.')
clash('side',[376,199,576,264],'rear','Side splits the tail into several points at different heights. Mirror two equal low spikes.')
clash('design',[907,1080,1245,1253],'rear','The large picture crowds the tips. Prefer the wider rear spacing.')
clash('top',[223,608,455,655],'rear','Merged centre facets hide the count. Propose three overlapping low stones.')
clash('side',[178,245,533,274],'top','The side stretches the wing to the tail. Use the common top and bottom tip station.')
cam=dict(top=dict(at=[19,632],px=556),bottom=dict(at=[1096,632],px=555),side=dict(at=[19,256],px=554),
 front=dict(at=[840,256],px=466*1.15),back=dict(at=[840,632],px=467*1.15,right=[0,1,0],up=[0,0,1]))
f=fits['sheet'];R=np.array(f['rotation']);x,y,z=-np.array(f['at'])@R
cam['three_quarter']=dict(at=[836-f['f']*x/z,470.5+f['f']*y/z],px=-f['f']/z,right=R[:,0].tolist(),up=R[:,1].tolist())
data=dict(sheet=(HERE/'references.png').relative_to(ROOT).as_posix(),out=HERE.relative_to(ROOT).as_posix(),zoom=2,crops=views,cameras=cam,perspective=fits,
 modules=modules,pieces=cards,exceptions=exc,length_px=L,span=SPAN,questions=['Confirm rear spread, centre light and the three low stones. All exceptions pending.'])
(HERE/'piece-map.json').write_text(json.dumps(data,indent=1)+'\n')
print(len(cards),'types',sum(c['count'] for c in cards),'solids')
