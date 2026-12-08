"""Round 6 approval drawing only. Coordinates are span from root and distance aft."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import numpy as np

here=Path(__file__).resolve().parent
S=2
page=Image.new('RGB',(1860*S,1100*S),'#101b30')
d=ImageDraw.Draw(page)
def xy(x,y):return round(x*S),round(y*S)
def label(x,y,t,size=28,colour='#f5f9ff',anchor='lt'):
 f=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',size*S)
 d.text(xy(x,y),t,font=f,fill=colour,anchor=anchor)
def pt(p):return xy(1740-3.15*p[0],173+3.15*p[1])
def line(points,colour,w):
 d.line([pt(p) for p in points],fill=colour,width=round(w*S),joint='curve')
def call(x,y,t,target,dx,dy):
 label(x,y,t,25)
 a=np.array(xy(x+dx,y+dy));b=np.array(pt(target));v=(b-a)/np.linalg.norm(b-a)
 n=np.array([-v[1],v[0]])
 d.line([tuple(a),tuple(b)],'#e4f6ff',3*S)
 d.polygon([tuple(b),tuple(b-16*S*v+6*S*n),tuple(b-16*S*v-6*S*n)],'#e4f6ff')

label(42,29,'Crystal Jet   /   Left wing',43)
label(44,108,'Chosen rear drawing',32,'#83eaff')
label(963,108,'Proposed slabs from above',32,'#83eaff')
ref=Image.open(here.parent/'edge/d/rear-rules.png').convert('RGB')
crop=ref.crop((14,347,834,933))
page.paste(crop.resize(xy(842,602),Image.Resampling.LANCZOS),xy(44,240))
d.line([xy(925,109),xy(925,975)],'#344462',2*S)

# Six different footprints. The back steps belong to the actual outline.
A=(0,0);B=(0,70);C=(57,96);D=(94,108.15);E=(97,148)
F=(137,181);G=(0,127);H=(47,151);I=(68,200);J=(163,215)
K=(171,196.73);T=(206,237)
slabs=[
 ([A,D,C,B],['#43cfff','#2051e2','#1889f3']),
 ([D,K,F,E,C],['#9c36fc','#6525e5','#552ce5','#7339fa']),
 ([B,C,E,F,H,G],['#1888ff','#1266eb','#193bd0','#152ab7','#216af6']),
 ([G,H,I,(72,211),(38,201),(34,196),(32,199),(0,190)],['#5235df','#4525bd','#25138d','#3719a6','#291789','#3820aa','#4131c2']),
 ([H,F,J,(167,230),(134,221),(132,216),(128,219),(94,210),I],['#6937fc','#9337fd','#5412b0','#5217ba','#5616bc','#3c13a2','#4322ba','#3018ab']),
 ([F,K,T,(194,236),(191,232),(176,229),J],['#d044ff','#a62cff','#7819d7','#741ac4','#891beb','#6416c9'])]
def bytes_to_rgb(c):return list(bytes.fromhex(c[1:]))
centres=[(26,57),(107,136),(46,124),(30,166),(105,196),(172,212)]
for (poly,colours),centre in zip(slabs,centres):
 d.polygon([pt(p) for p in poly],colours[0])
 for a,b,colour in zip(poly,poly[1:]+poly[:1],colours+[colours[0]]):
  # Keep the internal facets quieter than the actual overlapping edges.
  base=np.array(bytes_to_rgb(colours[0]))
  colour=tuple(np.rint(.37*base+.63*np.array(bytes_to_rgb(colour))).astype(int))
  d.polygon([pt(a),pt(b),pt(centre)],colour)
 line(poly+[poly[0]],'#b288ff',1.45)

# Coloured side walls distinguish height changes from the lighter cuts within a slab.
for path,side in [([B,C,D],1),([C,E,F,K],1),([G,H,F],1),([H,I],-1),([F,J],-1)]:
 shift=(0,4) if side==1 else (3,-1)
 wall=[(x+shift[0],y+shift[1]) for x,y in path]
 d.polygon([pt(p) for p in path+wall[::-1]],'#21104f')
 line(wall,'#321166',1.5)
 line(path,'#cc8fff',1.75)
 for a,b in zip(path,path[1:]):
  for t in np.linspace(0,1,140):
   u=np.array(a)*(1-t)+np.array(b)*t
   strength=max(0,1-u[0]/137)**1.2
   if strength:
    x,y=pt(u);r=(1.1+2*strength)*S
    colour=tuple(np.rint(np.array([185,113,255])*(1-strength)+np.array([54,255,255])*strength).astype(int))
    d.ellipse((x-r,y-r,x+r,y+r),colour)
line([A,D,K,T],'#ffeaff',2.5)
label(1760,450,'Body',22,'#83eaff')
call(1110,275,'Straight front edge',(116,133),220,26)
call(1043,515,'Shallow step',(105,157),190,12)
call(1474,894,'Short chips along the back',(132,216),17,-11)
call(963,975,'One sharp tip',T,95,-10)
label(44,898,'The other wing mirrors this one.',27)
label(44,949,'The loose crystals are separate from the wing.',24,'#b8cee8')
label(963,1042,'Six overlapping slabs. Cyan fades before the outer third.',26,'#83eaff')
page.resize((1860,1100),Image.Resampling.LANCZOS).save(here/'wing-layout.jpg',quality=97,subsampling=0)
