from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
from pathlib import Path
import numpy as np,json
D=Path(__file__).resolve().parent/'r01';P=D.parents[1]
sky=(141,204,251);bg=(9,29,39);mint=(150,248,191)
ref=Image.open(P/'edge/d/rear-rules.png').convert('RGB').resize((937,690))
art=Image.open(P/'edge/d/concept-d.png').convert('RGB').resize((1672,941))
def render(n,halo=True):
 a=Image.open(D/(n+'.png')).convert('RGBA');a=a.crop(a.getbbox());b=Image.new('RGB',a.size,sky);b.paste(a,mask=a.getchannel('A'))
 if halo:
  x=np.array(b,dtype=float);l=np.clip((x[:,:,1]-x[:,:,2]-14)/95,0,1)*np.clip((x[:,:,1]-100)/115,0,1)
  g=Image.fromarray(np.uint8(l*255));v=sum(np.array(g.filter(ImageFilter.GaussianBlur(r*a.width)),float)*w for r,w in [(.008,.29),(.024,.21)])
  b=Image.fromarray(np.uint8(np.minimum(255,x+v[:,:,None]*[.23,1,.32])))
 return b
def place(page,a,box):
 x,y,w,h=box;a=a.copy();a.thumbnail((w,h),Image.Resampling.LANCZOS);page.paste(a,(x+(w-a.width)//2,y+(h-a.height)//2))
def label(page,x,y,t,n=30,c=mint):
 ImageDraw.Draw(page).text((x,y),t,font=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',n),fill=c,anchor='lt')
def modules():
 page=Image.new('RGB',(1460,6*460),bg)
 for i,(n,box) in enumerate([('body',(350,30,585,470)),('lantern',(401,115,548,365)),('hood',(329,38,601,430)),('wing',(13,162,412,358)),('tail',(236,310,628,657)),('wisp',(564,517,623,579))]):
  y=i*460;label(page,26,y+12,'Drawing D');label(page,766,y+12,n.title());a=render('module-'+n,False)
  if n=='wing':a=a.crop((0,0,int(a.width*.44),a.height))
  for x,p in [(20,ref.crop(box)),(750,a)]:
   page.paste(sky,(x,y+60,x+690,y+448));p=p.resize((p.width*4,p.height*4));place(page,p,(x+10,y+67,670,372))
 page.save(D/'modules.jpg',quality=94)
if __name__=='__main__':modules()
