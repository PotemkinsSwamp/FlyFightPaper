from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import numpy as np,cv2,json
D=Path(__file__).resolve().parent
sky=(141,204,251);bg=(10,30,40);mint=(158,247,197)
def render(name,crop=True):
 a=Image.open(D/(name+'.png')).convert('RGBA')
 b=Image.new('RGB',a.size,sky);b.paste(a,mask=a.getchannel('A'))
 return b.crop(a.getbbox()) if crop else b
def label(page,x,y,text,size=34):
 ImageDraw.Draw(page).text((x,y),text,font=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',size),fill=mint,anchor='lt')
def pair(n,items,h):
 page=Image.new('RGB',(2032,h+84),bg)
 for i,(title,a) in enumerate(items):
  x=i*1024;label(page,x+22,22,title)
  page.paste(sky,(x,84,x+1008,h+84))
  k=min(978/a.width,(h-28)/a.height);a=a.resize((round(a.width*k),round(a.height*k)),Image.Resampling.LANCZOS)
  page.paste(a,(x+(1008-a.width)//2,84+(h-a.height)//2))
 page.save(D/(n+'.jpg'),quality=97,subsampling=0);return page
ref=Image.open(D.parents[1]/'eyes-reference.png').convert('RGB').crop((12,179,273,395))
a=pair('nose-comparison',[('Approved reference',ref),('Round 7   /   plain grey',render('reference-angle',False))],780)
b=pair('front-comparison',[('Straight ahead',render('front')),('Front quarter',render('quarter'))],650)
c=pair('angle-check',[('Above the nose',render('raised')),('Behind and above',render('rear'))],650)
page=Image.new('RGB',(2096,146+sum(q.height+30 for q in [a,b,c])),bg)
label(page,36,39,'PHANTOM     /     ROUND 7     /     SHAPE ONLY',46)
y=146
for q in [a,b,c]:page.paste(q,(32,y));y+=q.height+30
page.save(D/'phantom-for-alan.jpg',quality=97)
stats={}
for name in ['reference-angle','front','quarter','rear','raised']:
 p=np.array(render(name,False),float);mask=(p[:,:,1]-p[:,:,0]>22)&(p[:,:,1]-p[:,:,2]>22)
 count,ids,boxes,_=cv2.connectedComponentsWithStats(mask.astype('uint8'))
 stats[name]=[]
 for i in range(1,count):
  if boxes[i,-1]<15:continue
  pts=np.column_stack(np.where(ids==i));size=sorted(cv2.minAreaRect(pts.astype('f'))[1],reverse=True)
  stats[name].append([round(x,2) for x in size])
print(stats);(D/'projections.json').write_text(json.dumps(stats,indent=2))
