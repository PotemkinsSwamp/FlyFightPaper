from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import json
D=Path(__file__).resolve().parent
navy='#101e3b';sky='#b9dcf8';white='#f5f7ff';gold='#ffdb93'
p=Image.new('RGB',(1840,7900),navy);d=ImageDraw.Draw(p)
def text(x,y,s,n=31,c=white):
 f=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',n)
 assert x+d.textlength(s,font=f)<1800
 d.text((x,y),s,font=f,fill=c,anchor='lt')
def read(n,crop=True):
 a=Image.open(D/(n+'.png')).convert('RGBA')
 return a.crop(a.getbbox()) if crop else a
def panel(a,x,y,w,h,pad=18):
 d.rectangle((x,y,x+w-1,y+h-1),fill=sky)
 a=a.convert('RGBA');s=min((w-2*pad)/a.width,(h-2*pad)/a.height)
 a=a.resize((round(a.width*s),round(a.height*s)),Image.Resampling.LANCZOS)
 p.paste(a,(x+(w-a.width)//2,y+(h-a.height)//2),a)
def pair(y,title,a,title2,b,h):
 for x,name,img in [(40,title,a),(934,title2,b)]:
  text(x,y,name,33,gold);panel(img,x,y+58,866,h)
 return y+h+104
art=read('concept',False)
text(40,44,'ORIGAMI CRANE    /    FOLDED PAPER',29,gold)
text(40,102,'Cherry blossoms on short stems',56)
text(40,194,'Two blossoms sit under each wing. Each square tab follows the angle of the paper above it.',30)
y=pair(270,'Approved drawing',art.crop((0,18,902,478)),'Model from the front',read('low-front'),460)
y=pair(y,'Drawing from behind',art.crop((0,479,902,915)),'Model from behind',read('starter-rear'),460)
text(40,y,'Three opening stages at the same scale',36,gold);y+=65
for i,(name,label) in enumerate([('bud','Closed bud'),('half','Half open'),('bloom','Full bloom')]):
 x=40+i*594;text(x,y,label,30)
 for j,view in enumerate(['face','profile','back']):panel(read(name+'-'+view,False),x,y+48+j*520,570,505,4)
p.crop((0,y-75,1840,y+1620)).save(D/'opening-stages.jpg',quality=97,subsampling=0)
y+=1638
text(40,y,'The closed bud uses 132 triangles. The half-open flower and full bloom each use 262.',29);y+=85
y=pair(y,'Folded tabs under the wing',read('fit',False),'Side profile',read('side'),550)
for title,n,h in [('Straight behind','straight',700),('Chase camera','chase',990)]:
 text(40,y,title,35,gold);panel(read(n,n!='chase'),40,y+62,1760,h,0 if n=='chase' else 30);y+=h+103
text(40,y,'The higher chase angle hides part of each flower behind the wing. The stems stay short in every view.',29);y+=88
y=pair(y,'Swept wings',read('swept-rear'),'Heavy wings',read('heavy-rear'),455)
p.crop((0,0,1840,y)).save(D/'blossoms-for-alan.jpg',quality=96,subsampling=0)
