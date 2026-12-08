"""D rear coordinates on a 937 by 690 copy. Keep observations separate from proposed depths."""
from pathlib import Path
from PIL import Image,ImageDraw
import json,math
D=Path(__file__).resolve().parent
root=D.parents[3]
rear=Image.open(D/'../edge/d/rear-rules.png').convert('RGB').resize((937,690),Image.Resampling.LANCZOS)
hero=Image.open(D/'../edge/d/concept-d.png').convert('RGB').resize((1100,619))
sheet=Image.open(D/'../../model-sheets/mythical/phantom/phantom-sheet.png').convert('RGB')
axis=468
def mirror(p):return [(936-x,y) for x,y in p]
# Observed contours. The asymmetric central opening stays asymmetric.
traces={
 'centre':[(468,208),(478,236),(493,253),(492,293),(480,324),(453,346),(432,362),(431,329),(418,301),(424,263),(455,231)],
 'fore':[(461,119),(453,147),(438,166),(427,183),(432,158),(442,139)],
 'flank':[(530,259),(539,286),(548,307),(538,361),(531,328),(533,302)],
 'wing slit':[(368,248),(356,270),(346,282),(309,299),(327,280),(349,269)],
 'eye':[(454,78),(461,75),(466,81),(458,84),(450,94)],
 'wing':[(413,158),(372,186),(291,212),(171,240),(40,313),(17,333),(87,308),(122,318),(167,299),(135,356),(211,316),(246,319),(274,329),(304,298),(332,296),(374,323)],
 'outer spar':[(406,166),(350,195),(250,229),(140,270),(40,318)],
 'middle spar':[(408,166),(358,197),(297,237),(239,272),(190,313)],
 'inner spar':[(407,168),(379,202),(344,237),(312,272),(276,311)],
 'hood':[(468,113),(423,171),(382,244),(371,321),(397,280),(436,245),(468,208)],
 'lap':[(491,296),(480,325),(433,362),(389,393),(356,445),(413,409),(455,390),(481,360)],
 'outer tail':[(391,330),(356,406),(316,443),(286,492),(248,514),(291,496),(350,475),(405,401)],
 'middle tail':[(433,371),(404,443),(355,507),(307,563),(301,610),(330,558),(396,523),(445,443)],
 'long tail':[(493,350),(508,440),(470,518),(400,591),(386,650),(384,600),(415,553),(445,493),(450,427)]}
traces['right outer tail']=[(527,325),(556,358),(579,399),(609,427),(621,468),(617,501),(608,454),(563,427),(527,402)]
traces['right middle tail']=[(500,369),(541,398),(581,450),(588,479),(573,516),(579,476),(554,450),(516,434)]
# Measured old sheet sections, nose to back, top half width of hull excluding wings.
stations=[(35,1,278,283),(90,11,262,285),(135,20,248,287),(185,29,240,288),(211,34,238,288),(300,36,225,289),(365,36,229,283),(400,35,237,278),(470,21,247,271),(500,17,252,271)]
# Each side-view x is registered independently from the top.
def profile():
 return [[x,w,round(17+(x-35)*548/530,1)] for x,w,_,_ in stations]
def make():
 ref=Image.new('RGB',(2772,1631));ref.paste(sheet);ref.paste(hero,(1672,0));ref.paste(rear,(0,941));ref.save(D/'references.png')
 crops=dict(top=[5,430,580,870],bottom=[1090,430,1640,870],side=[4,200,575,303],front=[580,193,1085,334],back=[580,580,1085,692],oblique=[1090,45,1667,418],hero=[1672,85,2260,490],rear=[0,941,937,1631])
 cards=[];modules={}
 def add(group,name,pts,size,shape,finish,parent=1,heroPts=(),old=None):
  i=len(cards)+1;marks={k:[] for k in crops};marks.update(old or {})
  marks['rear']=[[x,y+941] for x,y in pts];marks['hero']=[[x+1672,y] for x,y in heroPts]
  c=dict(id=i,name=name,count=len(pts),count_in=['rear'],marks=marks,size=size,stud_size=[round(v*16.8/1040,3) for v in size],kind='body' if i==1 else 'plate',trace=shape,note=shape,finish=finish,hidden={k:('Superseded sheet lacks this detail.' if k!='hero' else 'Overlapped, omitted or seen edge-on in the large painting.') for k,v in marks.items() if not v})
  if i>1:c.update(parent=parent,of_parent=round(size[0]/cards[parent-1]['size'][0],4))
  cards.append(c);m=modules.setdefault(group,dict(pieces=[],views=[]));m['pieces'].append(i)
  for k,v in marks.items():
   if v and k not in m['views']:m['views'].append(k)
 def pair(x,y):return [(x,y),(936-x,y)]
 add('body','Fixed taper',[(469,112)],[790,166,119],'Pointed folded keel. Use section stations, widen under hood, taper behind flame. Continuous patterned belly.','satin',heroPts=[(118,412)],old=dict(top=[[167,654]],side=[[155,263]],front=[[835,282]],back=[[835,637]],bottom=[[1280,654]],oblique=[[1281,285]]))
 add('body','Recessed eyes',pair(457,82),[76,14,6],'Slanted almond cuts up the cheeks, flush luminous inserts. Hero tips (169,383) to (208,360).','spirit',heroPts=[(189,374),(148,361)],old=dict(top=[[145,641],[145,667]],front=[[816,267],[855,267]],side=[[135,267]],oblique=[[1227,317]]))
 add('lantern','Spirit',[(464,292)],[410,94,45],'One low tapered flame with curling inner tongues. Continue light behind the shoulder openings, trim hidden ends.','spirit',heroPts=[(346,225)])
 add('lantern','Straight rails',pair(443,283),[392,6,7],'Two dark square rails at +/-25. Parallel along body, below cloth. Only exposed spans need faces. No hoops.','bronze',heroPts=[(240,274)])
 add('cloth','Hood',[(414,216)],[402,183,5],'Taut folded shell. Cut the centre, both fore and flank apertures through it. Turn cut edges inward.','satin',heroPts=[(272,253)])
 add('cloth','Diagonal lap',[(449,367)],[220,116,5],'Low asymmetric bevel across the foot of the large opening. Overlap hood base.','satin',heroPts=[(377,240)])
 add('wing','Membrane',pair(224,283),[315,370,6],'Shallow concave cloth panels. Mirror left trace. Two deep trailing bites, one moving point. Cut wing slit over lit shoulder.','satin',heroPts=[(172,238),(428,311)],old=dict(top=[[333,574],[333,734]],bottom=[[1390,574],[1390,734]],side=[[341,260]],front=[[700,254],[969,254]],back=[[700,650],[969,650]],oblique=[[1237,155],[1450,270]]))
 for j,(n,x,y,l,w) in enumerate([('outer',158,265,476,9),('middle',239,273,370,8),('inner',313,272,277,7)]):
  add('wing',n+' spar',pair(x,y),[l,w,7],n+' spar trace. Taper to 2 at hem. Low diamond sections follow cloth downward.','bronze',7,[(478-j*44,319-j*6)])
 add('wing','Hanging hem',pair(157,327),[98,65,4],'Continuous with membrane. One flexible point between outer and middle spars, fixed at root.','satin',7,[(474,346)])
 for n,x,y,l,w in [('outer tail',347,445,230,49),('middle tail',389,501,315,65),('long tail',432,552,430,79)]:
  add('tail',n,([(x,y),(586,433)] if n=='outer tail' else [(x,y),(550,432)]) if n!='long tail' else [(x,y)],[l,w,5],n+' trace and shorter right trace where paired. Tapered curling ribbon. Stagger lengths as drawn. Two joints per strip.','satin',5,[(434,203)])
 add('wisps','Hover markers',[(248,549),(590,550),(97,335),(839,335)],[53,15,11],'One separate curved flame reused at four markers. Outer two positions proposed behind tips. Exclude smoke and painted projectiles.','spirit')
 exc=[]
 def clash(v,b,g,t):exc.append(dict(view=v,box=b,governs=g,why=t))
 clash('top',[222,605,567,698],'rear','Old twin ridges and fork replaced by lantern, hood and streamers.')
 clash('bottom',[1270,607,1629,696],'hero','Retain folded belly. Carry teal folds and muted spill around roots.')
 clash('side',[200,220,566,293],'rear','Height envelope only. Lose hard steps and fork.')
 clash('front',[590,204,1080,332],'side','Front height 121 at span 484 is too deep. Side height 66 governs.')
 clash('back',[590,600,1080,681],'rear','Old back lacks the shroud, openings and moving cloth.')
 clash('hero',[1810,150,2245,360],'rear','Oblique painting hides rails and changes folds. Rear sets openings, spars and overlaps.')
 clash('rear',[280,1110,650,1154],'brief','Omit duplicate top mounts and flying effects.')
 clash('rear',[242,1341,625,1600],'brief','Cap overhang at one third. Fewer larger tears. Smoke excluded.')
 cams=dict(top=dict(at=[35,654],px=530),bottom=dict(at=[1098,654],px=526),side=dict(at=[17,283],px=548),front=dict(at=[835,327],px=559),back=dict(at=[835,654],px=555),oblique=dict(at=[1099,399],px=480),hero=dict(at=[1736,470],px=602),rear=dict(at=[468,977],px=1040))
 # Approximate oblique axes from nose and tip chords. Refine perspective with actual mesh landmarks.
 cams['back'].update(right=[0,1,0],up=[0,0,1])
 cams['rear'].update(right=[0,1,0],up=[-.601815,0,.798636])
 for key,a,b in [('hero',.55,.45),('oblique',.43,.40)]:
  y=math.sqrt(1-a*a);cams[key].update(right=[a,y,0],up=[b,-a*b/y,math.sqrt(1-(b/y)**2)])
 data=dict(sheet=(D/'references.png').relative_to(root).as_posix(),out=D.relative_to(root).as_posix(),zoom=1,crops=crops,cameras=cams,modules=modules,pieces=cards,exceptions=exc,length_px=1040,span=904,traces=traces,sections=stations,registration=profile(),questions=['Confirm two rails and their exposure. Confirm hem, tail and wisps.'])
 (D/'piece-map.json').write_text(json.dumps(data,indent=1))
 assert 1040-790<=790/3 and all(min(c['size'])>0 for c in cards)
if __name__=='__main__':make()
