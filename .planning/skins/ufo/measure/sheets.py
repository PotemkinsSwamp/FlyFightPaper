"""Review drawings. Keep the observed plan separate from proposed depth."""
from traced import *
from PIL import ImageFont
INK='#14283b';MUTED='#41596b';PAPER='#f6fafc';GREEN='#00654e';GOLD='#ffdb60';GRAY='#c4d0db'
mp=json.loads((HERE/'piece-map.json').read_text())
def start(h,title,sub):
 global page,d
 page=Image.new('RGB',(1680,h),PAPER);d=ImageDraw.Draw(page)
 txt(60,58,title,44,INK,'lm',True);txt(60,116,sub,25,MUTED,'lm')
def txt(x,y,msg,n=25,c=INK,anchor='mm',bold=False):
 f=ImageFont.truetype('C:/Windows/Fonts/'+('segoeuib' if bold else 'segoeui')+'.ttf',n)
 bb=d.textbbox((x,y),str(msg),font=f,anchor=anchor)
 assert bb[0]>=0 and bb[2]<page.width and bb[1]>=0 and bb[3]<page.height,(msg,bb)
 d.text((x,y),str(msg),font=f,fill=c,anchor=anchor)
def line(p,c=INK,w=2):d.line(p,c,width=w,joint='curve')
def dot(x,y,i,r=19):
 d.ellipse((x-r,y-r,x+r,y+r),fill='white',outline=INK,width=2)
 txt(x,y-1,i,r+2,INK,'mm',True)
def source(box,at,k):
 im=Image.open(SHEET).convert('RGB').crop(box)
 # The crop may start on a wing. Explicit magenta key avoids sampling a part as background.
 a=np.asarray(im).copy();a[(a[:,:,0]>180)&(a[:,:,1]<80)&(a[:,:,2]>180)]=[246,250,252]
 page.paste(Image.fromarray(a).resize((round(im.width*k),round(im.height*k)),Image.Resampling.LANCZOS),at)
 return lambda x,y:(round(at[0]+(x-box[0])*k),round(at[1]+(y-box[1])*k))
def table(x,y,widths,rows,h=43,n=22):
 for i,row in enumerate(rows):
  Y=y+i*h;X=x
  d.rectangle((x,Y,x+sum(widths),Y+h-1),fill=INK if not i else ('#e7eff4' if i%2 else 'white'))
  for w,v in zip(widths,row):
   txt(X+w/2,Y+h/2-1,v,n,'white' if not i else INK);X+=w
def sections():
 start(1500,'UFO   /   Proposed saucer wing','The outline comes from the drawing. The thickness is my proposal. All dimensions use the same ruler, with the full nose-to-tail length set to 478.')
 txt(62,194,'Where the slices are taken',31,INK,'lm',True)
 txt(825,194,'Slices viewed from the side',31,INK,'lm',True)
 txt(825,243,'Front edge',23,MUTED,'lm');txt(1597,243,'Rear edge',23,MUTED,'rm')
 at=source((213,437,476,605),(87,267),2.53)
 for j,(name,o) in enumerate(CUTS):
  f,r=limits(o);y=at(0,637-o/W)[1];a=at(50+f,0)[0];b=at(50+r,0)[0]
  line([(a-23,y),(b+12,y)],INK,5);line([(a-23,y),(b+12,y)],GOLD,3);dot(a-42,y,name)
  Y=344+177*j;X=861;k=3.94
  t=np.linspace(0,1,401);hi,lo=section(o,t);centre=sample(SPAN_PROFILE,o,2)
  xs=X+t*(r-f)*k;ys=Y-(hi-centre)*k;zs=Y-(lo-centre)*k
  def fill(a,b,c):
   d.polygon(list(zip(xs[a:b],ys[a:b]))+list(zip(xs[a:b][::-1],zs[a:b][::-1])),fill=c)
  fill(0,len(t),GREEN)
  # Silver is on the surface only. The section interior stays solid green.
  s0,s1=[np.clip((sample(BAND,o/W,jj)-f)/(r-f),0,1) for jj in (2,4)]
  for heights in [ys,zs]:
   ii=(t>=s0)&(t<=s1);line(list(zip(xs[ii],heights[ii])),'#93a5b8',5)
  dot(814,Y,name)
  peak=round(X+.73*(r-f)*k);h=sample(SPAN_PROFILE,o)
  line([(peak,Y-h*k/2),(peak,Y+h*k/2)],GOLD,3)
  txt(peak,Y-h*k/2-23,f'{h:.0f} thick',23,INK,'mm',True)
  txt(X,Y+76,f'{o} out from centre     /     {r-f:.0f} from front to rear',23,MUTED,'lm')
 txt(60,754,'The three cuts avoid the four small socket areas.',23,MUTED,'lm')
 line([(60,818),(1620,818)],GRAY)
 txt(60,866,'How the wing fills out from front to back',31,INK,'lm',True)
 rows=[['Slice','Front lip','10% back','25% back','Halfway','73% back','90% back','Rear lip']]
 for name,o in CUTS:
  rows.append([name]+[f'{sample(SPAN_PROFILE,o)*sample(CHORD_PROFILE,t):.1f}' for t in (0,.1,.25,.5,.73,.9,1)])
 table(60,903,[130,190,195,205,205,220,210,205],rows,45,23)
 txt(60,1140,'From the front',31,INK,'lm',True)
 txt(1620,1140,'Grey shows the original thickness. Green shows the proposed wing.',23,MUTED,'rm')
 for sign in [-1,1]:
  for old,c in [(True,GRAY),(False,GREEN)]:
   top=[];bottom=[]
   for o in np.linspace(34,SPAN/2,220):
    if old:hi,lo=sample(SECTION,max(43,o/H))*H,sample(SECTION,max(43,o/H),2)*H
    else:hi,lo=section(o,.73)
    top.append((840+sign*o*3.55,1330-hi*3.55));bottom.append((840+sign*o*3.55,1330-lo*3.55))
   d.polygon(top+bottom[::-1],fill=c)
 d.polygon([(671,1245),(840,1222),(1009,1245),(962,1379),(840,1398),(718,1379)],fill='#8596a7')
 d.polygon([(750,1227),(840,1149),(930,1227),(840,1251)],fill=GREEN)
 txt(840,1451,'Maximum wing thickness drops from 52 to 32. Both wings narrow to a point. The centre body keeps its original depth.',25,MUTED)
 page.save(HERE/'wing-sections.png')
def numbered():
 start(1610,'UFO   /   Numbered measurement sheet','Numbers match the dimensions sheet. A mirrored pair shares one number. These are the original drawings, before the proposed changes.')
 for lower,box,X in [(False,(40,434,538,840),52),(True,(1102,434,1600,840),855)]:
  txt(X,181,'Underside' if lower else 'Top',32,INK,'lm',True)
  at=source(box,(X,227),1.53)
  for p in mp['pieces']:
   i=p['id'];marks=p['marks']['bottom' if lower else 'top']
   if not marks or (lower and i in (1,13)):continue
   mark=marks[-1] if i==8 else marks[0]
   x,y=at(*mark);dx,dy={1:(126,68),2:(-30,-91),3:(-38,75),4:(-28,-81),5:(0,88),
    6:(-46,-66),7:(0,92),8:(28,99),9:(45,-60),10:(-49,75),11:(36,-65),12:(84,-16),
    13:(-21,64),14:(25,-73),15:(-70,-46),16:(-84,-15),17:(-79,-43),18:(-47,-53),19:(0,-44),
    20:(64,0),21:(-73,-48),22:(-84,-15),23:(-79,-43),24:(-47,-53),25:(0,-44)}[i]
   line([(x,y),(x+dx,y+dy)],'white',5);line([(x,y),(x+dx,y+dy)],INK,2)
   d.ellipse((x-4,y-4,x+4,y+4),fill=GOLD,outline=INK)
   dot(x+dx,y+dy,i)
 line([(60,886),(1620,886)],GRAY)
 txt(60,931,'Side and front from the source sheet',30,INK,'lm',True)
 source((18,196,564,308),(52,994),1.46);source((612,194,1063,314),(905,985),1.57)
 txt(60,1213,'The side view stretches the wing to the tail. Both views above place the wing tip 61 units short of the tail.',23,MUTED,'lm')
 txt(60,1284,'Proposed additions     /     14-wide openings in 17-wide rims     /     One round rear outlet',30,INK,'lm',True)
 im=Image.open(HERE/'ufo-for-alan.jpg')
 for j,crop in enumerate([(45,1120,790,1278),(880,1120,1625,1278)]):
  page.paste(im.crop(crop),(65+j*801,1342))
 for i,x,y in [(26,581,1437),(27,669,1434),(28,1259,1418),(29,1239,1427)]:
  xx=x+({26:-42,27:38,28:110,29:-83}[i]);yy=1547
  line([(x,y),(xx,yy)],'white',5);line([(x,y),(xx,yy)],INK,2);dot(xx,yy,i)
 page.save(HERE/'numbered-sheet.png')
def dimensions():
 start(1900,'UFO   /   Piece dimensions','The ruler is 478 long and 416 across. Sizes are approximate overall extents per piece. Hidden depths and the four additions are proposed.')
 rows=[['No.','Part','Count','Longest','Across','Thickness','Group']]
 for p in mp['pieces']:
  i=p['id'];group=next(g for g,m in mp['modules'].items() if i in m['pieces'])
  size=p['size'] if i not in (15,21) else [240,1.6,2.4]
  rows.append([i,p['name'],p['count'],*[f'{v:g}' for v in size],group.capitalize()])
 table(60,174,[102,444,135,210,200,210,259],rows,48,24)
 txt(60,1670,'How to read these sizes',30,INK,'lm',True)
 for j,t in enumerate(['The curved wing and plate sizes include their sweep. Use the slice sheet for local wing thickness. The 32 maximum includes the silver plates.',
 'Plate and trim depths are maximums. Both faces thin together near the wing tips so the outer edge stays sharp.',
 'Thin plates, lights and trim sit partly inside their parent surfaces. Their exposed height is smaller than their full depth.',
 'There are 50 proposed pieces across 29 numbered types. The separate green domes are excluded.']):
  txt(60,1720+j*40,t,23,MUTED,'lm')
 page.save(HERE/'dimensions.png')
if __name__=='__main__':sections();numbered();dimensions()
