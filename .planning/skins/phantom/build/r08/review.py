from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
D=Path(__file__).resolve().parent
bg=(9,29,39);sky=(141,204,251);mint=(150,248,191)
def label(a,x,y,s,n=34):
 ImageDraw.Draw(a).text((x,y),s,font=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',n),fill=mint,anchor='lt')
def render(n,crop=False):
 a=Image.open(D/(n+'.png')).convert('RGBA');b=Image.new('RGB',a.size,sky);b.paste(a,mask=a.getchannel('A'))
 return b.crop(a.getbbox()) if crop else b
def place(page,a,x,y,w,h):
 k=min(w/a.width,h/a.height);a=a.resize((round(k*a.width),round(k*a.height)),Image.Resampling.LANCZOS)
 page.paste(a,(x+(w-a.width)//2,y+(h-a.height)//2))
ref=Image.open(D.parents[1]/'eyes-edges-marked.png').convert('RGB').crop((16,45,598,521))
near=render('reference-angle')
front=render('front',True)
pair=Image.new('RGB',(2032,904),bg)
for i,(title,img) in enumerate([("Alan's marked reference",ref),('Round 8   /   grey cloth and light',near)]):
 x=i*1024;label(pair,x+24,24,title);pair.paste(sky,(x,82,x+1008,904));place(pair,img,x+10,92,988,802)
pair.save(D/'nose-comparison.jpg',quality=98,subsampling=0)
panel=Image.new('RGB',(2032,955),bg);label(panel,24,23,'Straight ahead');panel.paste(sky,(0,82,2032,955));place(panel,front,36,116,1960,805)
panel.save(D/'front-view.jpg',quality=98,subsampling=0)
page=Image.new('RGB',(2096,2060),bg);label(page,34,38,'PHANTOM     /     ROUND 8     /     GREY NOSE STUDY',46)
page.paste(pair,(32,131));page.paste(panel,(32,1064));page.save(D/'phantom-for-alan.jpg',quality=98,subsampling=0)
