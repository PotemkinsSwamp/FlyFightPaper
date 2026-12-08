"""Review pages from Blender renders. Keep concept and model at matched rear spans."""
from shape import *
from PIL import ImageOps
out=B/'r04';art=Image.open(ART).convert('RGB')
def pic(n):return Image.open(out/(n+'.png')).convert('RGB')
def font(sz,b=False):return ImageFont.truetype('C:/Windows/Fonts/'+('segoeuib' if b else 'segoeui')+'.ttf',sz)
bg='#101b30';white='#f5f8ff';cyan='#7ceaff';soft='#c4d5ee'
def new(w,h):
 global page,d
 page=Image.new('RGB',(w,h),bg);d=ImageDraw.Draw(page)
def text(x,y,t,sz=31,c=white,b=True,anchor='lt'):
 f=font(sz,b);box=d.textbbox((x,y),t,font=f,anchor=anchor)
 assert box[0]>=0 and box[2]<page.width and box[3]<page.height,t
 d.text((x,y),t,c,font=f,anchor=anchor)
def box(im,x,y,w,h):page.paste(ImageOps.fit(im,(w,h),Image.Resampling.LANCZOS),(x,y))
def save(n):page.save(out/(n+'.jpg'),quality=97,subsampling=0)
# Project the nose and wing tips to register every isolated crop on the same ruler.
eye=np.array([5.6,0,3.78]);fwd=np.array([.57,0,.03])-eye;fwd/=np.linalg.norm(fwd)
right=np.array([0,1,0]);up=np.cross(right,fwd)
def proj(p):
 v=np.array(p)/L-eye
 return np.array([1400,920])+2800*210/36*np.array([v@right,-v@up])/(v@fwd)
nose=proj([0,0,0]);scale=(proj([433,SPAN/2,1])[0]-1400)/250
def mapped(im,crop):
 rect=((np.array(crop).reshape(2,2)-[1363,570])*scale+nose)*im.width/2800
 return im.crop(tuple(rect.round().astype(int).ravel()))
def pair(name,title,crop):
 ref=art.crop(crop);model=mapped(pic('module-'+name),crop)
 w,h=ref.size;k=min(814/w,1000/h);w,h=round(w*k),round(h*k)
 new(1720,h+156);text(860,22,title,37,white,True,'mt')
 for centre,label,im in [(438,'Approved rear detail',ref),(1282,'Isolated model',model)]:
  text(centre,82,label,28,cyan,True,'mt');box(im,centre-w//2,126,w,h)
 save('compare-'+name)
if 'modules' in sys.argv:
 for args in [('crest','01    Overlapping arrowheads and shield',(1293,620,1433,832)),
              ('body','02    Shoulder deck and nose light',(1283,557,1443,856)),
              ('blades','03    Shoulder blades',(1272,692,1454,911)),
              ('outlet','04    Three stepped rings and core',(1319,789,1407,876)),
              ('wings','05    Wing folds and leading edges',(1098,647,1628,834))]:
  if (out/('module-'+args[0]+'.png')).exists():pair(*args)
 new(1920,1390)
 text(42,30,'Crystal Jet   /   Individual cuts',45)
 text(42,101,'Each pair shows the rear drawing on the left and the isolated model on the right, at the same scale.',29,soft,False)
 for n,title,crop,x,y,w,h in [
  ('crest','01    Crest',(1321,620,1405,832),36,177,530,600),
  ('body','02    Body',(1300,557,1426,856),590,177,570,600),
  ('blades','03    Side blades',(1272,692,1454,911),1180,177,704,600),
  ('outlet','04    Outlet',(1319,789,1407,876),36,865,702,420),
  ('wings','05    Right wing',(1388,646,1628,834),766,865,1118,420)]:
  text(x+w/2,y,title,31,cyan,True,'mt')
  ref=art.crop(crop);model=mapped(pic('module-'+n),crop)
  k=min((w-12)/2/ref.width,h/ref.height);a,b=round(ref.width*k),round(ref.height*k)
  for j,im in enumerate([ref,model]):box(im,x+w//2-a-6+j*(a+12),y+54+(h-b)//2,a,b)
 save('modules')
 sys.exit()
new(2640,2250)
text(42,32,'Crystal Jet   /   Round 4',48)
text(2598,44,f'{len(T):,} triangles     /     4 objects',32,cyan,True,'rt')
crop=(1090,548,1636,920)
for j,(title,hero,rear) in enumerate([('Approved painting',art,art.crop(crop)),('Opaque shell',pic('hero'),mapped(pic('concept-rear'),crop)),('20% transparent shell',pic('hero-20'),mapped(pic('rear-20'),crop))]):
 x=42+j*862;text(x,118,title,36)
 box(hero,x,176,832,468);box(rear,x,680,832,567)
page.crop((0,0,2640,1284)).save(out/'comparison.jpg',quality=97,subsampling=0)
rearpage=Image.new('RGB',(2640,716),bg)
rearpage.paste(page.crop((0,94,2640,172)),(0,12));rearpage.paste(page.crop((0,664,2640,1265)),(0,92))
rearpage.save(out/'rear-comparison.jpg',quality=97,subsampling=0)
for j,(title,n) in enumerate([('Chase camera','chase'),('Underside','under'),('Core alone','core')]):
 x=42+j*862;text(x,1300,title,34);box(pic(n),x,1354,832,468)
for j,(title,n) in enumerate([('Straight behind','back-straight'),('Side profile','side')]):
 x=42+j*1300;text(x,1860,title,34);box(pic(n),x,1910,1256,302)
save('crystal-jet-for-alan')
new(1800,1200)
text(42,37,'Crystal Jet   /   Built measurements',45)
text(42,109,'One ruler for every view. The nose is at 0 and the two crystal tips end at 556.',29,soft,False)
box(pic('top'),42,178,1100,935)
for j,(x,y,title,desc) in enumerate([
 (112,0,'Blade and core','Inside prism, 483 long and 46 wide.'),
 (212,0,'Forward arrow','105 long. Its ridge rises to 46.'),
 (266,0,'Middle arrow','104 long. Its ridge rises to 52.'),
 (389,0,'Long shield','202 long. Its ridge rises to 54.'),
 (433,SPAN/2,'Wing span','483.5 across the two wing tips.'),
 (556,74.5,'Tail spread','149 across, extending 71 past the rim.'),
 (485,0,'Blue collar','52 wide by 40 high. The light sits inside.')],1):
 u=592+(x-278)*1100/(556*1.12);v=645.5-y*1100/(556*1.12)
 dx,dy=[(-40,115),(-65,-125),(0,142),(38,-149),(82,75),(-38,-89),(64,103)][j-1]
 d.line((u,v,u+dx,v+dy),bg,5);d.ellipse((u-5,v-5,u+5,v+5),white,bg,2)
 u+=dx;v+=dy;d.ellipse((u-23,v-23,u+23,v+23),bg,white,2)
 text(u,v,str(j),25,white,True,'mm')
 h=214+(j-1)*123;text(1190,h,str(j)+'    '+title,32,cyan);text(1190,h+51,desc,26,white,False)
text(42,1141,'At the starter plane size, the model is 16.8 studs long, 14.61 wide and 2.15 high.',27,soft,False)
save('measurements')
