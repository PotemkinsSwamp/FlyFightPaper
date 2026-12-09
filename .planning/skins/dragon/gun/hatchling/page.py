from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import json
D=Path(__file__).resolve().parent
W=1800;navy='#112c34';gold='#ffd079';sky='#bddff3';white='#f4faf8'
page=Image.new('RGB',(W,6700),navy);draw=ImageDraw.Draw(page)
def label(x,y,text,size=32,color=white,bold=True):
 font=ImageFont.truetype('C:/Windows/Fonts/'+('segoeuib' if bold else 'segoeui')+'.ttf',size)
 assert x+draw.textlength(text,font=font)<W-32
 draw.text((x,y),text,font=font,fill=color,anchor='lt')
def box(x,y,w,h):draw.rounded_rectangle((x,y,x+w-1,y+h-1),14,fill=sky)
def read(n,crop=True):
 a=Image.open(D/(n+'.png')).convert('RGBA');return a.crop(a.getbbox()) if crop else a
def put(a,x,y,w,h,scale=None):
 s=scale or min(w/a.width,h/a.height);a=a.resize((round(a.width*s),round(a.height*s)),Image.Resampling.LANCZOS)
 assert a.width<=w+1 and a.height<=h+1
 page.paste(a,(x+(w-a.width)//2,y+(h-a.height)//2),a)
label(52,42,'DRAGON    /    HATCHLING',28,gold)
label(50,98,'The same Dragon at one-fifth length',57)
label(52,190,'One closed mesh and a 256-pixel colour map. Four hatchlings together use 2,392 triangles.',32,white,False)
for j,(n,title) in enumerate([('dragon','Original    /    7,964 triangles'),('copy','Hatchling    /    598 triangles')]):
 x=50+860*j;label(x,272,title,34,gold);box(x,330,840,940)
 put(read(n),x+20,350,800,430,785/read('dragon').width)
 put(read(n+'-side'),x+20,804,800,213,790/read('dragon-side').width)
 put(read(n+'-rear'),x+20,1046,800,210,779/read('dragon-rear').width)
scores=json.loads((D/'scores.json').read_text())
label(52,1305,'Outline overlap at equal length     '+ '       '.join(k.title()+'  '+format(v,'.1%') for k,v in scores.items()),32)
label(52,1375,'Actual size beside the Dragon',36,gold)
box(50,1438,1700,520)
s=880/read('dragon').width
put(read('dragon'),76,1450,900,490,s)
for x,n,title in [(1030,'dragon','Original reduced'),(1390,'copy','Hatchling')]:
 put(read(n),x,1560,310,220,s*.2);label(x+155-int(draw.textlength(title,font=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',28))/2),1800,title,28,navy)
label(52,1998,'The toes and individual scales soften at this size. The main horns, gold ribs, bright eyes and tail fan still read.',30,white,False)
label(52,2084,'Four in flight',47)
label(52,2160,'Proposed centres sit 30% and 72% out along each wing. The wider spacing keeps neighbouring wingtips apart.',29,white,False)
y=2245
for n,title,h in [('front','From the front, just below the wings',590),('side','Side profile    /    all four line up in this view',440),('quarter','Looking across the formation',675),('below','From underneath',840),('chase','Chase camera    /    full frame',956)]:
 label(52,y,title,34,gold);y+=57;box(50,y,1700,h)
 if n=='chase':put(read(n,False),50,y,1700,h)
 else:put(read(n),74,y+23,1652,h-46)
 y+=h+48
label(52,y,'The feet and small spines merge into the body. Painted ribs and scales replace most of the raised detail.',30,white,False)
page.crop((0,0,W,y+84)).save(D/'hatchling-for-alan.jpg',quality=96,subsampling=0)
