from PIL import Image as I, ImageDraw, ImageFont, ImageOps, ImageFilter, ImageChops
from pathlib import Path
D=Path(__file__).resolve().parent
ref=I.open(D.parent/'concept/concept.png').convert('RGB')
sky=(138,202,254)
dark='#10232c'
def render(name,trim=True):
 a=I.open(D/(name+'.png')).convert('RGBA')
 if trim:a=a.crop(a.getbbox())
 bg=I.new('RGB',a.size,sky)
 bg.paste(a,mask=a.getchannel('A'))
 r,g,b,alpha=a.split()
 m=ImageChops.multiply(alpha,ImageChops.subtract(g,ImageChops.lighter(r,b))).point(lambda v:max(0,v-80))
 for k in (.005,.014):
  h=m.filter(ImageFilter.GaussianBlur(a.width*k))
  f=h.point(lambda v:v//6)
  bg=ImageChops.add(bg,I.merge('RGB',(f,h,f)))
 return bg
def save(a,name):a.save(D/(name+'.jpg'),quality=96,subsampling=0)
p=I.new('RGB',(1920,6200),dark)
draw=ImageDraw.Draw(p)
def label(x,y,t,n=32,c='#eafffa'):
 font=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',n)
 assert x+draw.textlength(t,font=font)<1920
 draw.text((x,y),t,font=font,fill=c,anchor='lt')
def panel(x,y,w,h,a,pad=0):
 draw.rectangle((x,y,x+w-1,y+h-1),fill=sky)
 a=ImageOps.contain(a,(w-pad*2,h-pad*2),I.Resampling.LANCZOS)
 p.paste(a,(x+(w-a.width)//2,y+(h-a.height)//2))
def pair(y,h,t,u,a,b,pad=24):
 label(40,y,t);label(972,y,u)
 panel(40,y+54,908,h,a);panel(972,y+54,908,h,b,pad)
 return y+h+100
label(40,36,'Phantom   /   Short-chain lanterns',50,'#96f6cd')
y=pair(128,460,'Rear   /   Approved painting','Rear   /   Fitted model',ref.crop((18,475,916,927)),render('rear'),32)
save(p.crop((0,0,1920,y-14)),'rear-comparison')
ch=render('chase',False);save(ch,'chase-camera')
label(40,y,'Chase camera   /   Full frame')
panel(40,y+54,1840,1035,ch)
y+=1120
label(40,y,'The preview moves both pairs farther out under the spars so the tail clears all four panes.',29,'#96f6cd')
y+=80
label(40,y,'Straight behind')
panel(40,y+54,1840,390,render('straight'),28)
y+=490
y=pair(y,610,'Front quarter   /   Painting','Front quarter   /   Model',ref.crop((6,6,800,449)),render('hero'))
y=pair(y,360,'Side   /   Painting','Side   /   Model',ref.crop((804,37,1665,441)),render('side'))
y=pair(y,650,'Under the wing','Two interlocking iron links',render('attachment'),render('links'),0)
y=pair(y,410,'Three sizes   /   Painting','One lantern scaled for comparison',ref.crop((966,530,1642,828)),render('sizes'))
label(40,y,'296 triangles per lantern. The flame is painted. The soft halo previews the glow.',28,'#96f6cd')
save(p.crop((0,0,1920,y+80)),'lanterns-for-alan')
