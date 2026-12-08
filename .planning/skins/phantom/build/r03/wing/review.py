from PIL import Image,ImageDraw,ImageFont,ImageFilter
from pathlib import Path
import numpy as np,json
D=Path(__file__).resolve().parent
bg='#091e29';sky=(141,204,251);mint='#98f5c4';white='#eff8fa';grey='#c1d5de'
def text(p,x,y,s,size=26,c=white,b=False):
 f=ImageFont.truetype('C:/Windows/Fonts/segoeui'+('b' if b else '')+'.ttf',size)
 d=ImageDraw.Draw(p);box=d.textbbox((x,y),s,font=f,anchor='lt')
 assert box[2]<p.width and box[3]<p.height
 d.text((x,y),s,anchor='lt',font=f,fill=c)
def raw(name):
 a=Image.open(D/(name+'.png')).convert('RGBA');b=Image.new('RGB',a.size,sky);b.paste(a,mask=a.getchannel('A'));return b
def crop(a,box,size):
 return a.transform(size,Image.Transform.EXTENT,box,Image.Resampling.BICUBIC,fillcolor=sky)
def fit(a,size):
 b=Image.new('RGB',size,sky);a=a.copy();a.thumbnail((size[0]-40,size[1]-32),Image.Resampling.LANCZOS);b.paste(a,((b.width-a.width)//2,(b.height-a.height)//2));return b
# Same orthographic registration used in the first two rounds. Both panels
# cover the same rectangle in the 937 by 690 working copy of the drawing.
box=(3,118,441,363);size=(1052,588)
ref=Image.open(D/'../../../edge/d/rear-rules.png').convert('RGB')
left=crop(ref,tuple(x*(ref.width/937 if i%2==0 else ref.height/690) for i,x in enumerate(box)),size)
px=1800/(.443*1040);cx=468-.245*1040;cy=36+1040*(.36*.60192-.007*.79856)
def registered(n):
 return crop(raw(n),tuple(900+(x-cx)*px if i%2==0 else 525+(x-cy)*px for i,x in enumerate(box)),size)
def pair(a,b,ta,tb):
 page=Image.new('RGB',(2160,702),bg)
 for x,img,title in [(20,a,ta),(1088,b,tb)]:
  text(page,x+5,29,title,35,mint,True);page.paste(img,(x,91))
 return page
rear=pair(left,registered('rear'),'Approved rear drawing','Round 3   /   left wing only')
rear.save(D/'wing-comparison.jpg',quality=97,subsampling=0)
over=raw('checker-top').transpose(Image.Transpose.ROTATE_270)
over=over.crop((89,345,1172,1160))
checks=pair(registered('checker-rear'),fit(over,size),'Checkerboard   /   rear angle','Checkerboard   /   straight down')
checks.save(D/'checker-comparison.jpg',quality=96,subsampling=0)
p=Image.new('RGB',(2220,1755),bg)
text(p,54,38,'PHANTOM     /     LEFT WING STUDY',47,white,True)
text(p,54,112,'Three exposed spars follow the cloth. The tear and its green light come directly from round 1.',31,grey)
p.paste(rear,(30,169));p.paste(checks,(30,889))
text(p,54,1617,'Both checker views use the same mapping as the cloth. The rear angle makes the squares look shorter.',29,grey)
text(p,54,1671,'The cut on the right includes a narrow strip of the original hood. The rest of the plane is outside this study.',29,grey)
p.save(D/'phantom-wing-for-alan.jpg',quality=96,subsampling=0)
# Magnify the exact same shoulder region in paint and checker renders.
def shoulder(n):return crop(raw(n),(1160,103,1756,926),(766,1058))
p=Image.new('RGB',(1600,1190),bg)
for x,n,s in [(22,'rear','Shoulder   /   painted'),(812,'checker-rear','Same shoulder   /   checkerboard')]:
 text(p,x,34,s,32,mint,True);p.paste(shoulder(n),(x,99))
p.save(D/'shoulder.jpg',quality=97,subsampling=0)
