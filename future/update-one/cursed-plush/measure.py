"""Rebuild with Python, numpy, Pillow, reportlab and PyMuPDF on Windows.
Run swatch.py first and pass the same output directory here."""
import sys,json,subprocess,tempfile
from pathlib import Path
import numpy as np
from PIL import Image
from reportlab import rl_config
rl_config.useA85=0
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics as fm
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor
import pymupdf as pdf
out=Path(sys.argv[1]) if len(sys.argv)>1 else Path('.')
ref=Path('../concepts/cursed-plush.png')
source=Image.open(ref).convert('RGB')
U=16.83/465
K=445/1232
modules=['Shell','Face','Soft parts','Wings','Spine','Tail']
# Local extents of one copy in plan px, including depth. S and F are normalized
# from the supplementary profile and front. T thickness is a design allowance.
rows=[]
def card(group,name,size,par,src,marks,notes,kind='plate'):
    i=len(rows)+1
    mk={v:[] for v in ['top','hero','rear']}
    for v,m in zip(mk,marks):
        if m:mk[v]=[list(m)] if isinstance(m[0],int) else m
    count=max(1,max(map(len,mk.values())))
    rows.append(dict(id=i,module=modules[group],name=name,size=list(size),kind=kind,parent=par,
        of_parent=round(size[0]/(rows[par-1]['size'][0] if par else 465),3),source=src,
        marks=mk,count=count,count_in=[v for v,m in mk.items() if len(m)==count],note=notes))
card(0,'Core cushion',(465,83,58),None,'P/S',[(1256,461),(729,365),(1184,945)],'Point to blunt twin hem. Oval aft section.','body')
card(0,'Nose sleeve',(144,63,43),1,'P/S',[(1257,137),(143,818),(1184,629)],'Taper to one point. Sleeve shares the core surface.','surface')
card(0,'Stuffed hood',(134,123,81),1,'P/S',[(1206,242),(386,416),(1131,688)],'Squat dome over nose. Compress under ears.','loft')
card(0,'Nose patch',(36,27,2),2,'P/T',[(1257,114),(189,746),(1184,611)],'Turquoise cap wraps the seam. Dark blanket stitch.')
card(1,'Button',(36,36,8),3,'F/T',[[],(320,456),[]],'Black rolled rim. Sink into front on viewer left.')
card(1,'Pink thread',(21,21,3),5,'F/T',[[],(352,489),[]],'Two crossed passes through the button.','cord')
card(1,'Lime cross',(26,24,4),3,'F/T',[[],(470,503),[]],'Two soft cords on viewer right. Keep ends blunt.','cord')
card(1,'Zipper tapes',(100,5,3),3,'F/T',[[],[(309,542),(335,598)],[]],'Two curved brass rows. Teeth repeat in the print.','cord')
card(1,'Slider',(14,10,6),8,'F/T',[[],(493,577),[]],'Folded brass clasp rides the right corner.')
card(1,'Pull loop',(29,13,3),9,'F/T',[[],(495,633),[]],'Pear-shaped hole. Swing from clasp, not chin.')
card(1,'Grin lining',(96,22,12),3,'F/T',[[],(354,567),[]],'Curved plum gusset. Open to 40 px on cue.','loft')
card(1,'Felt tooth row',(83,12,6),11,'F/T',[[],(411,577),[]],'One scalloped strip with six soft points.','loft')
card(1,'Tongue',(47,31,7),11,'A/T',[[],[],[]],'Hidden at rest. Round plush tip and sewn groove.','loft')
card(2,'Pink ear',(89,36,14),3,'P/S',[(1193,200),(291,432),(1105,672)],'Padded ribbon. Hinge at crown. Fold down and out.','loft')
card(2,'Aqua ear',(89,36,14),3,'P/S',[(1319,201),(570,459),(1261,675)],'Mirror pink. Keep the repaired tip and black thread.','loft')
card(3,'Wing panels',(227,101,13),1,'P/S',[[(1158,301),(1326,276)],[(352,344),(727,539)],[(1062,781),(1294,778)]],'Swept and padded. Thin from 13 to 5 px at tips.','loft')
card(3,'Wing heart',(53,48,4),16,'P/T',[(1144,338),(782,526),(1035,807)],'Tilt point outboard. Pink inset stitch inside hem.')
card(3,'Square patches',(34,30,3),16,'P/T',[[(1340,315),(1365,341)],[(300,288),(309,356)],[(1304,797),(1341,823)]],'Two staggered aqua patches on opposite wing.')
card(3,'Cotton openings',(38,21,14),16,'P/T',[[(1080,393),(1409,333)],[(235,151),(939,510)],[(954,881),(1404,791)]],'One cluster per wing. Tufts break the silhouette.','loft')
card(3,'Crossed hems',(223,11,2),16,'P/T',[[(1112,384),(1383,377)],[(200,253),(824,597)],[(1004,868),(1376,851)]],'Dark raised X stitches on a pinched outer welt.','cord')
card(4,'Heart cushion',(83,74,8),3,'P/T',[(1256,257),(685,318),(1182,700)],'Pink over compressed velvet. Dimple beneath X.')
card(4,'Split lips',(135,13,9),1,'P/T',[[(1237,362),(1273,362)],[(542,334),(564,371)],[(1161,822),(1204,822)]],'Roll inward to meet. Pull apart under load.','loft')
card(4,'Lacing',(124,29,3),1,'P/T',[(1255,339),(576,337),(1184,805)],'One run of five X bays. Thread stays anchored.','cord')
card(4,'Light lining',(114,16,3),1,'A/T',[[],[],[]],'Hidden beneath 22. Taper to both ends.')
card(5,'Pink fin',(96,46,10),1,'P/S',[(1230,448),(691,170),(1156,859)],'Sewn upright with rounded swept crest. Pink left.','loft')
card(5,'Aqua fin',(96,46,10),1,'P/S',[(1284,448),(797,196),(1210,872)],'Mirror pink. Same height. Narrow hem.','loft')
card(5,'Tail cuffs',(36,13,6),1,'P/T',[[(1235,491),(1276,491)],[],[(1158,955),(1205,955)]],'Two shallow stuffed rolls. Clear the trail exit.','loft')
# Wing local long and short axes from the traced panel, not the plan bounding box.
traces={
 '2':[(1225,180),(1231,145),(1240,106),(1248,67),(1258,33),(1265,66),(1273,115),(1284,179)],
 '3':[(1190,247),(1198,210),(1217,187),(1248,176),(1275,177),(1304,190),(1321,215),(1320,252),(1302,283),(1256,300),(1207,287)],
 '4':[(1237,122),(1241,108),(1251,100),(1262,101),(1273,109),(1275,123),(1254,127)],
 '14':[(1239,195),(1229,180),(1214,176),(1197,181),(1176,194),(1156,215),(1158,232),(1176,238),(1193,225),(1210,204),(1226,207)],
 '15':[(1274,193),(1287,181),(1304,179),(1325,189),(1343,205),(1351,231),(1340,242),(1325,236),(1303,210),(1286,206)],
 '16L':[(1190,248),(1156,281),(1110,324),(1062,372),(1030,408),(1032,417),(1062,410),(1120,391),(1178,369),(1216,355),(1215,295)],
 '16R':[(1319,248),(1356,283),(1412,336),(1449,374),(1475,408),(1473,418),(1437,406),(1377,385),(1331,367),(1295,355),(1296,294)],
 '17':[(1130,360),(1122,332),(1124,318),(1136,313),(1148,327),(1161,324),(1173,333),(1164,346)],
 '18a':[(1325,304),(1330,300),(1351,301),(1357,306),(1357,327),(1326,330)],
 '18b':[(1349,329),(1378,326),(1383,353),(1352,357)],
 '21':[(1256,299),(1223,276),(1214,251),(1220,234),(1238,227),(1256,239),(1271,227),(1291,232),(1297,252),(1284,279)],
 '23':[(1242,310),(1268,334),(1243,358),(1268,382),(1245,404),(1261,426)],
 '25':[(1215,478),(1216,432),(1216,402),(1226,395),(1236,400),(1243,434),(1244,488),(1224,491)],
 '26':[(1265,486),(1270,435),(1277,397),(1290,395),(1298,404),(1299,455),(1290,491)]}
side=[(78,360),(141,342),(237,324),(318,308),(451,284),(465,254),(512,215),(602,184),(672,178),(728,187),(790,215),(825,245),(1100,249),(1408,262),(1428,286),(1433,345),(1425,378),(1390,396),(1250,413),(811,415),(497,415),(287,394),(138,372)]
face={'5':[(644,692),(650,661),(680,639),(714,634),(744,653),(747,682),(726,706),(697,716),(660,709)],
 '7':[(798,659),(860,710),(830,685),(853,657),(805,705)],
 '8u':[(622,727),(650,735),(734,742),(818,742),(879,737),(905,730)],
 '8l':[(623,742),(644,765),(685,782),(735,789),(805,787),(866,776),(902,748)],
 '10':[(888,756),(898,757),(915,806),(913,824),(901,832),(886,829),(881,812),(886,780)]}
issues=[
 ('hero',[194,372,634,543],'Pink is on the viewer left from both ends. Lock ear and fin colours to the rear. Keep the button on front left.','rear'),
 ('hero',[190,105,351,239],'The hero doubles one cotton tear. Use two openings total as seen overhead and from behind.','top'),
 ('hero',[632,269,755,369],'Heart slides onto the flank. Centre it on the back of the hood.','rear'),
 ('rear',[1129,820,1236,968],'Fins look shorter with foreshortening. Use the plan footprint and side height.','top')]
# Fit the projected basis to the nose, port and starboard wing tips, and tail.
def basis(at,tail,left,right):
    a=(np.array(tail)-at)*[1,-1]
    b=(np.array(left)-right)*[1,-1]*465/445
    M=np.array([a,b]).T
    L=np.linalg.norm(M,ord=2)
    zz=np.eye(2)-M@M.T/L**2
    z=np.array([zz[0,1]/np.sqrt(zz[1,1]),np.sqrt(zz[1,1])])
    B=np.c_[M/L,z]
    return dict(at=at,px=round(L,2),right=B[0].round(5).tolist(),up=B[1].round(5).tolist(),tail=tail,left=left,right_tip=right)
cams={'top':dict(at=[1258,33],px=465,right=[0,-1,0],up=[-1,0,0]),'hero':basis([34,945],[821,263],[1029,526],[188,126]),'rear':basis([1184,571],[1184,966],[869,879],[1498,879])}
data={'sheet':ref.as_posix(),'out':str(out),'zoom':2,'cameras':cams,'length_px':465,
 'scale':dict(length=16.83,span=445*U,axes='X aft, Y toward plan left, Z up'),
 'modules':{m:[r['id'] for r in rows if r['module']==m] for m in modules},
 'crops':dict(top=[1015,20,1495,511],hero=[17,57,1036,960],rear=[850,551,1512,985]),
 'pieces':rows,'traces':traces,'supplement':{'source':'elevations.png','side':side,'front':face},
 'exceptions':[dict(view=a,box=b,why=c,governs=d) for a,b,c,d in issues]}
with tempfile.TemporaryDirectory() as tmp:
    f=Path(tmp)/'map.json'
    data['out']=tmp
    f.write_text(json.dumps(data))
    msg=subprocess.check_output([sys.executable,'-B','../../../.claude/skills/concept-to-blender/sheet_tools.py','map',str(f)],text=True)
    print(msg)
    assert 'map and build agree' in msg
data['out']='.'
Path('map.json').write_text(json.dumps(data,indent=1)+'\n')

# Print edition. Coordinates are in the original artwork throughout.
W,H=1200,850
ink='#251c3e';purple='#633393';aqua='#006d74';pink='#a91d64';muted='#5d5573';paper='#fbfaf7';white='#ffffff'
for name,path in [('book','trebuc'),('bold','trebucbd'),('num','consola'),('heavy','segoeuib')]:
    fm.registerFont(TTFont(name,'C:/Windows/Fonts/'+path+'.ttf'))
p=canvas.Canvas('measure.pdf',pagesize=(W,H),invariant=1)
p.setTitle('Cursed Plush / Pattern book and material test')
def box(x,y,w,h,c=white,r=10):
    p.setFillColor(HexColor(c));p.roundRect(x,H-y-h,w,h,r,stroke=0,fill=1)
def line(x,y,X,Y,c=ink,w=1):
    p.setStrokeColor(HexColor(c));p.setLineWidth(w);p.line(x,H-y,X,H-Y)
def label(x,y,s,size=16,c=ink,font='book',align='left',limit=None):
    s=str(s)
    w=fm.stringWidth(s,font,size)
    if limit:assert w<=limit,(s,w,limit)
    if align=='center':x-=w/2
    if align=='right':x-=w
    assert x>=0 and x+w<=W,(s,x,w)
    p.setFont(font,size);p.setFillColor(HexColor(c));p.drawString(x,H-y,s)
def para(x,y,w,s,size=17,lead=23,c=muted,font='book'):
    words=s.split();row=''
    for t in words:
        if fm.stringWidth((row+' '+t).strip(),font,size)>w:
            label(x,y,row,size,c,font);y+=lead;row=''
        row=(row+' '+t).strip()
    label(x,y,row,size,c,font);return y
def page(i,tag,title,sub):
    box(0,0,W,H,paper,0)
    label(42,37,'TOYBOX TAKEOVER     /     CURSED PLUSH                                              '+tag.upper(),14,purple,'heavy')
    label(1158,37,'SECRET    /    0%d'%i,15,pink,'heavy','right')
    label(40,87,title,38,ink,'heavy')
    label(43,117,sub,17,muted,limit=1115)
    line(42,804,1158,804,'#dcd4de')
    label(42,829,'UPDATE 1     /     DESIGN REVIEW                                      Cursed Plush     +     Loose Threads',13,muted,'bold')
    label(1158,829,'PATTERN BOOK     /     %02d'%i,13,aqua,'heavy','right')
def pic(file,crop,x,y,w,h,r=12):
    with Image.open(file) as im:iw,ih=im.size
    l,t,b,d=crop or (0,0,iw,ih)
    k=min(w/(b-l),h/(d-t));w=(b-l)*k;h=(d-t)*k
    p.saveState()
    q=p.beginPath();q.roundRect(x,H-y-h,w,h,r)
    p.clipPath(q,stroke=0)
    p.drawImage(str(file),x-l*k,H-y-(ih-t)*k,iw*k,ih*k)
    p.restoreState()
    return lambda xy:(x+(xy[0]-l)*k,y+(xy[1]-t)*k)
def dot(x,y,num,c=ink,r=11):
    p.setStrokeColor(HexColor(white));p.setFillColor(HexColor(c));p.setLineWidth(1.15)
    p.circle(x,H-y,r,stroke=1,fill=1)
    label(x,y+r*.36,num,r*1.04,white,'heavy','center')
def marks(view,f,ids):
    for a in rows:
        if a['id'] in ids:
            for m in a['marks'][view]:
                dot(*f(m),a['id'],[ink,pink,purple,aqua,pink,ink][modules.index(a['module'])])
def trace(f,points,c,closed=True,width=1.4):
    pts=[f(q) for q in points]
    if closed:pts.append(pts[0])
    for A,B in zip(pts,pts[1:]):line(*A,*B,c,width)
def note(x,y,w,h,t,s,c=purple):
    box(x,y,w,h,'#f0ebf4' if c==purple else '#e4f3f2' if c==aqua else '#fae9f0')
    label(x+17,y+27,t,17,c,'heavy',limit=w-32)
    last=para(x+17,y+52,w-34,s,16,21,ink)
    assert last<y+h-5,(t,last,y+h)
def dim(x,y,X,Y,s):
    vert=x==X
    line(x,y,X,Y,ink,1.2)
    for u,v in [(x,y),(X,Y)]:line(u-6*vert,v-6*(not vert),u+6*vert,v+6*(not vert),ink,1.5)
    p.saveState();p.translate((x+X)/2,H-(y+Y)/2);p.rotate(90 if vert else 0)
    w=fm.stringWidth(s,'bold',15)+18
    p.setFillColor(HexColor(ink));p.roundRect(-w/2,-12,w,24,6,fill=1,stroke=0)
    p.setFont('bold',15);p.setFillColor(HexColor(white));p.drawCentredString(0,-5,s);p.restoreState()
def end():p.showPage()
page(1,'Overall dimensions','Cursed Plush  /  Cutting the pattern','Original overhead drawing. Numbers follow the cloth and hardware across all views. Dimensions use the starter plane.')
f=pic(ref,(1019,20,1490,509),42,142,565,591)
for k in ['2','3','16L','16R','25','26']:trace(f,traces[k],'#ffefbe',k!='2',1.3)
marks('top',f,[1,2,3,4,14,15,16,17,18,19,20,21,22,23,25,26,27])
a,b=f((1030,33));c,d=f((1475,498))
dim(a,753,c,753,'445 px   /   16.11 studs')
dim(626,b,626,d,'465 px   /   16.83 studs')
label(675,166,'01    /    Starter fit',19,purple,'heavy')
for i,(t,v) in enumerate([('Tip to tail','465 px     16.83 st'),('Overall span','445 px     16.11 st'),('Nose to dome','143 px      5.18 st'),('Head width','123 px      4.45 st'),('Body behind head','83 px      3.00 st'),('Heart width','83 px      3.00 st'),('Fin rise, proposed','46 px      1.66 st')]):
    y=208+i*36;line(675,y+11,1157,y+11,'#ddd5e4')
    label(675,y,t,17,ink,'bold');label(1157,y,v,18,aqua,'num','right')
note(670,466,488,137,'How to read the pattern','One pixel on the overhead drawing is %.5f studs. Use the original artwork for the shape and the new studies for movement. The pale lines follow the main cut edges.'%U,aqua)
note(670,619,488,152,'Fit to check before the build',"This keeps Rex's 16.83-stud length. The span is 1.32 studs wider than Rex. Keep the stuffed wing shape and check the chase view and clearances before settling the fit.",pink)
end()
page(2,'Assembly key','What goes where','Numbers mark the artwork as drawn. See page 7 for conflicting colours and details. The open tongue and lining are on page 6.')
p.saveState()
region=p.beginPath()
for j,(x,y) in enumerate([(42,141),(741,141),(741,406),(762,437),(762,588),(485,588),(485,788),(42,788)]):
    if j:region.lineTo(x,H-y)
    else:region.moveTo(x,H-y)
region.close()
p.clipPath(region,stroke=0)
f=pic(ref,(17,54,1047,961),42,141,720,650)
marks('hero',f,range(1,28))
p.restoreState()
box(495,624,260,139,'#e4f3f2')
label(514,655,'Hidden from this angle',17,aqua,'heavy')
for i,s in enumerate(['13   Tongue inside the grin','24   Lining behind the laces','27   Cuffs at the tail']):label(514,684+25*i,s,16,ink,'bold')
for j,(title,span) in enumerate([('Body and nose','01 - 04'),('Face and tongue','05 - 13'),('Floppy ears','14 - 15'),('Padded wings','16 - 20'),('Heart and lacing','21 - 24'),('Fins and exit','25 - 27')]):
    y=153+j*39
    box(790,y,103,30,[ink,pink,purple,aqua,pink,ink][j],6)
    label(841,y+21,span,16,white,'bold','center');label(914,y+21,title,17,ink,'bold')
g=pic(ref,(848,542,1517,990),787,408,373,254)
marks('rear',g,[14,15,17,18,19,21,23,25,26,27])
para(792,696,356,'The heart sits above the laces. The two dark openings between the cuffs stay clear for the trail. Neither the grin nor the button should show through the back.',16,22)
end()
page(3,'Elevation study','Depth, taper and seam placement','The original has no true side view. Use these supplementary traces as estimates. All heights below are provisional.')
def profile(x,y,w,pts,c):
    xy=np.array(pts);l,t=xy.min(axis=0);k=w/np.ptp(xy[:,0])
    f=lambda a:(x+(a[0]-l)*k,y+(a[1]-t)*k)
    def fill(path,col):
        q=p.beginPath()
        for i,m in enumerate(path):
            X,Y=f(m)
            if i==0:q.moveTo(X,H-Y)
            else:q.lineTo(X,H-Y)
        q.close();p.setFillColor(HexColor(col));p.setStrokeColor(HexColor(ink));p.setLineWidth(1.5);p.drawPath(q,fill=1)
    fill(pts,c);return f,fill
box(42,142,1116,323,'#eae9f1')
f,fill=profile(83,260,916,side,'#ba96ce')
fill([(1187,251),(1266,94),(1297,79),(1378,38),(1408,41),(1370,260)],'#eb74a4')
fill([(1239,286),(1326,130),(1427,97),(1449,113),(1403,291)],'#61c7cf')
fill([(630,343),(862,332),(1264,347),(1285,360),(1271,371),(635,375)],'#9564ac')
fill([(648,198),(693,186),(734,198),(766,245),(761,317),(727,341),(693,324),(679,248)],'#72d5d7')
trace(f,[(458,277),(530,298),(645,310),(620,340),(533,354),(467,327),(455,285)],'#713452')
for X,Y,i in [(304,353,2),(586,244,3),(544,321,11),(721,275,15),(887,357,16),(1298,148,25),(1379,215,26),(1052,298,1)]:dot(*f((X,Y)),i)
for X,Y1,Y2,l in [(440,283,412,'43'),(836,245,415,'58'),(1107,251,406,'53')]:
    x,y=f((X,Y1));dim(x,y,x,f((X,Y2))[1],l+' px')
label(70,182,'HEIGHT ABOVE BELLY',15,aqua,'heavy')
label(70,219,'81 px   /   2.93 studs',27,ink,'heavy')
label(70,240,'Crown at rest, excluding ears',16,muted)
label(71,450,'1,355 px in the side study = 465 plan pixels. Height labels are converted to plan pixels.',16,ink,'bold')
note(42,487,531,139,'A   /   Belly and wing','The side wing shows 38 px at the root. Scale by 465 / 1,355 for 13 px, or 0.47 studs. Reduce to 5 px at the soft stitched hem. Keep the belly shallow below the wing.',aqua)
note(590,487,568,139,'B   /   Crest and tail','The side study shows unequal fins and two visible eyes. Both are perspective errors. Use equal fins, rising 46 plan pixels from the deck. The far eye disappears in a true side view.',pink)
label(44,665,'Body stations measured from the nose',19,purple,'heavy')
for j,(pos,width,depth) in enumerate([(0,0,0),(74,34,24),(143,63,43),(206,123,81),(262,90,58),(325,83,56),(397,82,54),(465,76,42)]):
    x=44+139*j;box(x,680,131,100,'#eee9f1',6)
    label(x+12,708,'+%d px'%pos,16,purple,'heavy')
    label(x+12,734,'W   %.2f st'%(width*U),15,ink,'num')
    label(x+12,761,'H   %.2f st'%(depth*U),15,ink,'num')
end()

for j,group in enumerate([rows[:13],rows[13:]]):
    page(4+j,'Piece cards','Body and expression' if not j else 'Wings, heart and tail',
         'Local long axis x width x depth for one copy. The parent column gives its number and the length ratio. All sizes are targets.')
    box(42,140,1116,37,ink,6)
    for x,t in [(53,'ID'),(89,'Piece'),(235,'Qty'),(277,'Pixels'),(403,'Studs'),(561,'Parent'),(666,'Key'),(721,'Shape and construction')]:
        label(x,164,t,14,white,'heavy')
    for i,a in enumerate(group):
        y=180+37*i
        box(42,y,1116,36,white if i%2 else '#eeeaf2',2)
        dot(63,y+18,a['id'],purple,11)
        label(89,y+23,a['name'],15,ink,'bold',limit=145)
        label(245,y+23,a['count'],15,aqua,'heavy')
        label(277,y+23,'x'.join(map(str,a['size'])),15,ink,'num')
        label(403,y+23,'x'.join('%.2f'%(n*U) for n in a['size']),15,ink,'num')
        label(561,y+23,('%02d / %d%%'%(a['parent'],round(a['of_parent']*100))) if a['parent'] else 'root',14,muted,'num')
        label(666,y+23,a['source'],14,aqua,'bold')
        label(721,y+23,a['note'],14,ink,limit=433)
    label(45,730,'P   Original plan       S   New side view       F   New front view       A   Pose study       T   Proposed relief or hidden depth',16,purple,'bold')
    para(45,759,1090,'Measure cloth rows as a group. The button thread and embroidered X each count as one motif. The nose sleeve follows the core surface and adds no second shell. Small parts need attachment tests before these allowances can become final dimensions.',15,20)
    end()
page(6,'Pose studies','A quick lick and a longer awakening','Proposed motion limits. The idle gesture can play with the ears down. A combo takes priority and opens the back.')
g=pic('../concepts/cursed-plush-lick.png',None,77,140,1116,348)
dot(*g((1072,380)),13,pink)
for x,t in [(79,'01    /    Peek between the teeth'),(427,'02    /    Sweep over the zipper'),(776,'03    /    Nudge the pull and retract')]:
    label(x,507,t,16,purple,'heavy')
h=pic('../concepts/cursed-plush-heartbeat.png',None,42,529,452,255)
for i,xy in [(14,(647,164)),(15,(1007,168)),(21,(814,304)),(23,(804,494)),(24,(837,550))]:dot(*h(xy),i)
note(519,529,639,118,'Idle   /   0.85 seconds, proposed','Allow the tongue 1.70 studs of visible length and 1.12 across. Curl around the upper zipper by 0.32 s, reach the slider by 0.62 s and tuck away. Keep the brass pull outside the cloth.',aqua)
note(519,654,639,128,'Awake   /   10 seconds','Rear study shows the ear tips rising by about 52 px at a 608 px span, or 1.38 studs. Open the seam to 0.58 studs under the black crosses. The brightest light coincides with the second heartbeat.',pink)
end()
page(7,'Drawing conflicts','Which drawing wins?','These are proposed corrections. The geometry stays on paper until the views and sizes are approved.')
f=pic(ref,(175,306,629,671),42,145,313,240)
g=pic(ref,(1019,155,1488,506),391,145,320,240)
h=pic(ref,(859,553,1513,988),750,145,408,240)
for X,T in [(43,'Front quarter'),(391,'Overhead'),(750,'Chase camera')]:label(X,413,T,17,ink,'heavy')
for i,(t,s) in enumerate([
('01    /    Left and right',"Pink appears on the left from both ends. Keep pink on the pilot's left and aqua on the right. From in front the ears and fins will swap sides. Keep the face as drawn."),
('02    /    Chest or spine','The heart drifts down the flank in the hero. Keep it high on the back of the hood, between the ears, to match the chase drawing.'),
('03    /    Tufts and tears','Three clusters in the hero become two from behind. Keep two ragged openings. Let one have two small tufts so the profile stays uneven.'),
('04    /    Width versus depth','The new front gives a 344 / 1,232 head ratio, within 2% of 123 / 445. The new side gives a shorter hood. Keep 134 px from the plan and use the side for height only.'),
('05    /    Fin height','The side study shows about 215 px versus 190 px of rise. Use the lower height for both. The fin height is a compromise with the original back view.'),
('06    /    Blind spots','The underside and inner mouth are unseen. Continue the grape cloth underneath with a pinched belly seam. Keep the tongue behind one row of felt teeth at rest.')]):
    x=42+(i%2)*564;y=431+(i//2)*121
    note(x,y,552,114,t,s,[purple,aqua,pink][i//2])
end()
page(8,'Surface test','Plush material under two lights','Same colour, normal and roughness maps in both tests. The relief is simulated on a flat sample. No plane geometry or Studio lighting.')
for x,t,s in [(42,'Original wing crop',None),(417,'Light from upper left','Left'),(792,'Light from the right','Right')]:
    if s:pic(out/(s+'.png'),None,x,142,363,363)
    else:pic(ref,(162,82,460,380),x,142,363,363)
    label(x,535,t,18,ink,'heavy')
for x,s in [(42,'Color'),(222,'Normal'),(402,'Roughness')]:
    pic(out/(s+'.png'),None,x,573,161,161)
    label(x,763,s,15,purple,'bold')
pic(out/'LeftFar.png',None,590,575,96,96)
label(590,696,'96 px',15,aqua,'heavy')
note(706,565,451,212,'What needs real depth','The test shows stitch holes, a turquoise patch and cotton. The cotton blends into one clump at distance. Build the edge tufts and main spine laces with real thickness. Use the maps for the fine nap, small blanket stitches and dents. Test the final texture scale on the wing in FlightTest.',aqua)
end()
page(9,'Close details','Face and fastenings','Measurements transferred from the new front study. The face is 344 source pixels wide. A few stitches can move when the cloth pulls.')
g=pic('../concepts/cursed-plush-lick.png',(0,99,724,588),42,147,672,455)
for i,xy in [(5,(251,198)),(6,(270,266)),(7,(461,267)),(8,(400,390)),(8,(360,469)),(9,(530,393)),(10,(550,497)),(11,(458,422)),(12,(346,420)),(13,(288,440))]:dot(*g(xy),i)
label(742,170,'FRONT FIT    /    SOURCE PIXELS',14,purple,'heavy')
for j,(t,v) in enumerate([('Wing span','1,232'),('Head','344'),('Button rim','102'),('Zipped grin','280'),('Mouth gap','62'),('Loop length','79'),('Loop width','36')]):
    y=215+41*j
    label(742,y,t,17,ink,'bold')
    label(1152,y,v+' px',17,aqua,'num','right')
    line(742,y+12,1152,y+12,'#ddd5e4')
para(742,523,404,'Use the frontal span for local sizes only. Multiply by 445 / 1,232 to convert to the plan. The close-up at left shows the intended expression.',16,22)
note(42,622,535,153,'Needlework   /   Original close-up','The main button measures about 82 px in the hero. The pink X fills just over half its diameter. Keep the rim dark and let the thread sit proud. Use a short line of glints on the zipper.',purple)
note(593,622,565,153,'A mouth with room to move','The tongue should tuck behind the teeth. The pull swings from its loop and clears the tongue. A lining under both tapes keeps the opening dark when the grin widens. Check the full arc before placing the seams.',aqua)
end()
p.save()
doc=pdf.open('measure.pdf')
for j,q in enumerate(doc):
    q.get_pixmap(matrix=pdf.Matrix(1.35,1.35)).save(str(out/('sheet%d.png'%(j+1))))
    q.get_pixmap(matrix=pdf.Matrix(.54,.54)).save(str(out/('check%d.png'%(j+1))))
print('Pages',len(doc),'groups',len(rows),'copies',sum(r['count'] for r in rows))
