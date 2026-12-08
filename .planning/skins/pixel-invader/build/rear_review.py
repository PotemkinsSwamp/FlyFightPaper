"""Same-span comparison, with the actual game camera kept separate."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import numpy as np,sys
B=Path(__file__).resolve().parent
r=B/sys.argv[1]
art=Image.open(B.parents[1]/'next-round/short-fins/pixel-invader/pixel-invader.png').convert('RGB')
def render(name,folder=r):return Image.open(folder/(name+'.png')).convert('RGB')
def bounds(im):
 a=np.asarray(im,dtype=int)
 y,x=np.where(np.max(abs(a-a[0,0]),axis=2)>70)
 return x.min(),y.min(),x.max()+1,y.max()+1
def label(x,y,t,n=31):
 d.text((x,y),t,font=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',n),anchor='lm',fill='#162440')
def paste(im,x,y,w,h):page.paste(im.resize((w,h),Image.Resampling.LANCZOS),(x,y))
def aligned(im,box,x,y,w,h):
 # Match wing span and the wing centre line. Uniform scale preserves thickness.
 l,t,u,b=box;scale=840/(u-l);cx=(l+u)/2;cy=t+.57*(b-t)
 page.paste(im.transform((w,h),Image.Transform.AFFINE,(1/scale,0,cx-w/(2*scale),0,1/scale,cy-h*.56/scale),Image.Resampling.BICUBIC,fillcolor=im.getpixel((0,0))),(x,y))
page=Image.new('RGB',(2000,1648),'#f5f8fb');d=ImageDraw.Draw(page)
label(48,52,'Pixel Invader',46)
label(48,127,'Concept from behind');label(1016,127,'Revised model at a similar angle')
rear=render('concept-rear');print('rear bounds',bounds(rear))
# Crop the inset clear of the neighbouring illustration and title.
# Keep its original proportions and the same wing span as the model.
crop=art.crop((1166,590,1640,821))
page.paste(crop.resize((881,429),Image.Resampling.LANCZOS),(76,193))
aligned(rear,bounds(rear),1044,193,881,429)
label(48,741,'Original model in the chase camera');label(1016,741,'Revised model in the same chase camera')
for x,folder in [(48,B/'r01'),(1016,r)]:paste(render('chase',folder),x,778,936,526)
label(48,1361,'Side profile before');label(1016,1361,'Side profile after')
for x,folder in [(48,B/'r01'),(1016,r)]:
 im=render('side-'+folder.name)
 paste(im,x,1401,936,206)
page.save(r/'rear-comparison.jpg',quality=97,subsampling=0)
