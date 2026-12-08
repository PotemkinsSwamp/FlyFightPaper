"""Measured drawings only. Raw artwork clicks stay separate from proposed dimensions.
Run python -B structure.py. All dimensions use a 480-unit nose-to-tail ruler.
"""
from traced import *
from PIL import ImageFont
import json
ink='#162440'; grey='#435671'; line='#c5d1df'; paper='#f8fafc'
cyan='#04fcfe'; pink='#f402c3'; tip='#fd03e5'; lime='#c4fc1d'; red='#ae3821'; teal='#00685f'
# Clockwise around the near wing in the approved picture. Last point is the root rear.
art=np.array([[868,445],[1097,521],[1159,480],[1257,511],[1306,477],[1381,498],
 [1421,469],[1487,489],[1498,465],[1559,482],[1598,448],[1539,430],[1527,441],
 [1428,409],[1413,421],[1304,387],[1267,414],[1217,398],[1232,388],[1047,332]])
# Use the two edges of the lime square as local axes. Perspective makes this approximate.
uv=(art-art[0])@np.linalg.inv([[72,22],[61,-42]])
# Keep the top drawing's root station and chord, and the requested total span.
# Round corners in pairs to keep each stair square. Order is distance out, distance back.
wing=[(37,249),(116,249),(116,279),(151,279),(151,305),(176,305),
 (176,328),(189,328),(189,344),(209,344),(209,370),(189,370),(189,362),
 (156,362),(156,353),(120,353),(120,333),(104,333),(104,341),(37,341)]
# Proposed cross sections. Start, end, overall width, height, stripe width, map ID.
# Split at independent hull shoulders. All heights include caps. Top stripe never overhangs.
nose=[(0,24,15,13,15,2),(24,50,24,19,22,3),(50,81,30,28,28,4),
 (81,116,46,37,33,5),(116,120,63,37,33,5),(120,163,63,46,37,6),
 (163,170,78,46,37,6),(170,203,78,59,38,7),(203,242,78,59,38,8),
 (242,337,78,70,34,9),(337,373,78,70,0,1),(373,432,78,35,0,1),(432,449,33,35,0,1)]
rails=[(373,404,54,15),(404,427,70,16),(427,480,54,17)]
def start(h,title,sub):
 global page,d
 page=Image.new('RGB',(1680,h),paper);d=ImageDraw.Draw(page)
 txt(65,65,title,47,ink,'lm');txt(65,126,sub,27,grey,'lm')
def txt(x,y,s,n=26,c=ink,anchor='mm'):
 f=ImageFont.truetype('C:/Windows/Fonts/'+('segoeuib' if n>=29 else 'segoeui')+'.ttf',n)
 d.text((x,y),str(s),font=f,fill=c,anchor=anchor)
def path(p,c=ink,w=3):d.line(p,fill=c,width=w,joint='curve')
def dot(x,y,s):
 d.ellipse((x-19,y-19,x+19,y+19),fill='white',outline=ink,width=2)
 txt(x,y-1,s,22)
def dim(a,b,y,s):
 path([(a,y),(b,y)],grey,2)
 for x in (a,b):path([(x,y-10),(x,y+10)],grey,2)
 txt((a+b)/2,y-24,s,25)
def table(x,y,widths,rows,h=46):
 for i,row in enumerate(rows):
  Y=y+i*h
  d.rectangle((x,Y,x+sum(widths),Y+h-1),fill=ink if not i else ('#e8eef5' if i%2 else 'white'))
  X=x
  for w,v in zip(widths,row):
   txt(X+w/2,Y+h/2-2,v,23,'white' if not i else ink);X+=w
def save(name):page.save(HERE/(name+'.png'))
def compare():
 start(1450,'Where the wing changes shape','White dots mark the corners in the approved picture. Both outlines below use the same scale at the wing root and tip.')
 im=Image.open(ART).crop((810,300,1630,556)).resize((1476,461))
 page.paste(im,(102,179))
 pts=[(102+(x-810)*1.8,179+(y-300)*1.8) for x,y in art]
 path(pts+[pts[0]],'white',3)
 for i,(x,y) in enumerate(pts):
  d.ellipse((x-5,y-5,x+5,y+5),fill='white',outline=ink)
 for i,s,xx,yy in [(1,'First step',620,688),(16,'Rear notch',875,198),(10,'Tip',1440,306)]:
  x,y=pts[i];path([(xx,yy+22 if yy<y else yy-22),(x,y)],ink,6);path([(xx,yy+22 if yy<y else yy-22),(x,y)],'white',2)
  d.rounded_rectangle((xx-108,yy-24,xx+108,yy+24),10,fill='white')
  txt(xx,yy-2,s,29)
 txt(70,773,'Measuring sheet',32,red,'lm');txt(880,773,'Proposed outline from the approved picture',31,teal,'lm')
 raw=stairs([(36,73,295,387)]+WING[1:]+[TIP])
 for j in (0,1):
  X=80+810*j
  def point(a,b):return (X+a*680,850+b*285)
  a=[point((o-36)/156,(x-295)/92) for x,o in raw]
  b=[point((o-39)/170,(x-249)/92) for o,x in wing]
  p=[a,b][j];d.polygon(p,fill='#f4dcd7' if not j else '#cbede6')
  path(p+[p[0]],[red,teal][j],5)
  if j:
   for u,v in uv:
    x,y=point(u/uv[9,0],v/uv[-1,1]);d.ellipse((x-5,y-5,x+5,y+5),fill=ink)
  dim(X,X+680*[47/156,77/170][j],826,['30%','45%'][j])
  txt(X,1280,['The front steps back early. The rear only steps out.','The longer front edge and rear notch give the wing more shape.'][j],23,ink,'lm')
 txt(70,1365,'Dark dots show the picture corners after correcting the viewing angle using the lime square. Perspective leaves some uncertainty.',23,grey,'lm')
 txt(70,1405,'The first step measures about 46% in the picture. The proposed 45% keeps the corners square and both wings identical.',23,grey,'lm')
 save('wing-study')
def plan():
 start(1570,'Pixel Invader    /    Proposed structure','Read from the nose at 0 to the fin tips at 480. All distances use that same ruler. Circled numbers identify parts.')

 Y=lambda o:700+2.35*o
 # Equal scale in both directions is essential for plan proportions.

 X=lambda a:240+2.35*a
 dim(X(0),X(480),198,'480 long')
 for o in [-209,209]:path([(X(370)+5,Y(o)),(1490,Y(o))],grey,2)
 path([(1480,Y(-209)),(1480,Y(209))],grey,2)
 d.rectangle((1400,670,1560,730),fill=paper);txt(1480,698,'418 wide',29)
 def rect(a,b,l,r,c):d.rectangle((X(a),Y(l),X(b),Y(r)),fill=c,outline=ink,width=2)
 for k in [-1,1]:
  p=[(X(a),Y(k*o)) for o,a in wing];d.polygon(p,fill=pink,outline=ink,width=3)
  rect(344,370,*sorted([189*k,209*k]),tip)
  rect(282,313,*sorted([53*k,84*k]),lime)
  for a,o,i in [(320,108,11),(357,199,12),(297,68,13)]:dot(X(a),Y(k*o),i)
 for a,b,w,h,t,i in nose:
  rect(a,b,-w/2,w/2,ink)
  if t:rect(a,b,-t/2,t/2,lime if i==8 else cyan)
 rect(344.5,371.5,-13.5,13.5,lime)
 for a,i in [(12,2),(37,3),(65,4),(100,5),(145,6),(186,7),(222,8),(290,9),(358,10)]:dot(X(a),Y(0),i)
 dot(X(333),Y(-28),1)
 for k in [-1,1]:
  for a,b,h,i in rails:
   rect(a,b,*sorted([16*k,32*k]),cyan);dot(X((a+b)/2),Y(24*k),i)
  path([(X(466),Y(32*k)),(X(488),Y(65*k))]);dot(X(488),Y(65*k),14)
 for a,s,y in [(0,'Nose   0',570),(480,'End   480',455)]:
  x=X(a);end=Y(-24 if a else -8)
  path([(x,y+23),(x,end)],grey,2);txt(x,y,s,26)
 txt(650,442,'Wing starts at 249',26)
 path([(650,465),(650,516),(X(249),516)],grey,2)
 txt(1280,355,'Fins start at 373',26)
 path([(1240,378),(X(373),440),(X(373),Y(-32))],grey,2)
 txt(70,1245,'Side profile',34,ink,'lm')
 base=1470
 for a,b,w,h,t,i in nose:
  d.rectangle((X(a),base-h*2.35,X(b),base),fill=ink)
  if t:d.rectangle((X(a),base-h*2.35,X(b),base-(h-7)*2.35),fill=lime if i==8 else cyan)
 for a,b,h,i in rails:
  d.rectangle((X(a),base-h*2.35,X(b),base-31*2.35),fill=ink)
  d.rectangle((X(a),base-h*2.35,X(b),base-(h-7)*2.35),fill=cyan)
 d.rectangle((X(249),base-48*2.35,X(362),base-16*2.35),fill='#455276',outline=ink)
 d.rectangle((X(344),base-48*2.35,X(370),base-23*2.35),fill=tip)
 path([(X(249),base-48*2.35),(X(370),base-48*2.35)],pink,6)
 path([(X(242),base-70*2.35),(X(480),base-70*2.35)],teal,2)
 txt(510,1245,'Ridge and fin peaks both reach 70',25,teal)
 for a,h in [(24,19),(50,28),(81,37),(120,46),(170,59),(242,70),(404,70),(452,54)]:
  x=X(a+5);y=base-h*2.35
  label_y=min(y-44,base-70*2.35-44) if a==452 else y-44;path([(x,y-4),(x,label_y+19)],grey,2);txt(x,label_y,h,23)
 txt(70,1380,'Heights',24,grey,'lm')
 txt(840,1522,'The wing sits 16 above the belly and is 32 thick. The rear deck drops to 35 so the fins can extend back without rising above the ridge.',23)
 save('structure')
