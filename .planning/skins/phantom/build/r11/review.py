from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
from pathlib import Path
import numpy as np,json
D=Path(__file__).resolve().parent;P=D.parents[1]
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
  if n in ('body','hood'):a=a.crop((int(a.width*.37),0,int(a.width*.63),a.height))
  if n=='wing':a=a.crop((0,int(a.height*.23),int(a.width*.44),int(a.height*.67)))
  for x,p in [(20,ref.crop(box)),(750,a)]:
   page.paste(sky,(x,y+60,x+690,y+448));p=p.resize((p.width*4,p.height*4));place(page,p,(x+10,y+67,670,372))
 page.save(D/'modules.jpg',quality=94)
if __name__=='__main__' and (D/'module-body.png').exists():modules()
def panel(title,a,w=1560,h=810,caption=None):
 p=Image.new('RGB',(w,h+120 if caption else h+80),bg);label(p,26,23,title,34)
 p.paste(sky,(0,80,w,80+h));place(p,a,(34,100,w-68,h-40))
 if caption:label(p,22,h+93,caption,21,(204,223,231))
 return p
def pair(t1,a,t2,b,w=1000,h=750):
 p=Image.new('RGB',(2*w+14,h+80),bg)
 for i,(t,c) in enumerate([(t1,a),(t2,b)]):
  x=i*(w+14);label(p,x+20,22,t,34);p.paste(sky,(x,80,x+w,h+80));c=c.resize((c.width*2,c.height*2),Image.Resampling.LANCZOS);place(p,c,(x+18,92,w-36,h-24))
 return p
def full(n):
 a=Image.open(D/(n+'.png')).convert('RGBA');b=Image.new('RGB',a.size,sky);b.paste(a,mask=a.getchannel('A'))
 c=render(n);b.paste(c,a.getbbox()[:2]);return b
def report():
 import cv2
 from scipy.ndimage import binary_fill_holes
 # Register the unaltered orthographic render by camera scale and nose.
 a=Image.open(D/'concept-rear.png').convert('RGBA')
 scale=1040*1.01/a.width;M=np.float32([[scale,0,468-scale*a.width/2],[0,scale,36+520*.601815-scale*a.height/2]])
 arr=cv2.warpAffine(np.array(a),M,ref.size)
 model=Image.new('RGB',ref.size,sky);model.paste(Image.fromarray(arr),mask=Image.fromarray(arr[:,:,3]))
 # Outline of D traced without the hanging accessories, smoke, duplicate top boxes or loose lights.
 left=[(468,36),(455,78),(430,109),(401,160),(367,188),(274,218),(181,240),(92,275),(18,333),(85,310),(119,317),(164,301),(135,356),(211,317),(245,320),(275,331),(301,302),(343,303),(369,321),(352,384),(386,350),(357,410),(317,441),(338,426),(309,470),(267,497),(247,528),(286,494),(350,477),(389,448),(347,514),(320,547),(301,605),(335,550),(392,524),(426,491),(401,573),(385,619),(387,652)]
 right=[(409,597),(457,556),(508,484),(535,459),(529,434),(556,448),(580,479),(573,516),(590,478),(572,437),(605,458),(619,504),(619,466),(597,420),(557,352),(586,383),(566,324)]
 outline=left+right+[(936-x,y) for x,y in left[1:19][::-1]]
 mask=Image.new('1',ref.size);ImageDraw.Draw(mask).polygon(outline,fill=1);r=np.asarray(mask)
 count,ids,stats,_=cv2.connectedComponentsWithStats(np.uint8(arr[:,:,3]>127))
 m=binary_fill_holes(ids==1+np.argmax(stats[1:,4]))
 def stats_of(a,mask):
  q=np.asarray(a.convert('L'))[mask];return [round(q.mean(),2),*np.percentile(q,[10,90]).round(2),round(100*(q<30).mean(),2)]
 metrics=dict(rear_iou=round((r&m).sum()/(r|m).sum(),4),drawing=stats_of(ref,r),model=stats_of(model,m))
 print(metrics);(D/'metrics.json').write_text(json.dumps(metrics,indent=2))
 overlay=np.array(model);cv2.polylines(overlay,[np.array(outline,np.int32)],True,(255,203,81),2);Image.fromarray(overlay).save(D/'rear-overlay.png')
 blur=ImageFilter.GaussianBlur(.03*ref.width)
 pair('Drawing D   /   3% blur',ref.filter(blur),'Phantom   /   3% blur',model.filter(blur)).save(D/'blur.jpg',quality=95)
 rear=pair('Approved rear drawing',ref,'Phantom   /   same angle',model)
 chase=panel('Chase camera   /   full frame',full('chase'),2014,1140)
 close=pair('Drawing D   /   lantern',ref.crop((306,109,631,422)),'From the chase camera   /   enlarged',render('chase').crop((365,0,696,258)),740,560)
 hero=pair('Approved painting',art.crop((0,132,914,763)),'Phantom   /   matching angle',render('hero'),1000,720)
 straight=panel('Straight behind',render('straight'),2014,325)
 under=panel('Underside',render('under'),2014,1030)
 for name,p in [('rear-comparison',rear),('chase-camera',chase),('lantern-closeup',close),('hero-comparison',hero)]:p.save(D/(name+'.jpg'),quality=96,subsampling=0)
 pair('Round 4   /   chase detail',render('../r04/chase'),'Round 11   /   chase detail',render('chase'),1050,550).save(D/'chase-detail.jpg',quality=97,subsampling=0)
 pair('Round 4   /   rear',render('../r04/concept-rear',False),'Round 11   /   rear',render('concept-rear',False)).save(D/'rear-progress.jpg',quality=96)
 nose=pair('Eye reference',Image.open(P/'eyes-reference.png').convert('RGB').crop((12,179,273,395)).resize((1044,864),Image.Resampling.LANCZOS),'Round 11   /   nose',full('nose'),940,740)
 tail=pair('Rear drawing   /   tail',ref.crop((218,303,680,676)),'Round 11   /   tail',model.crop((218,303,680,676)),940,740)
 for name,page in [('nose-comparison',nose),('tail-comparison',tail)]:page.save(D/(name+'.jpg'),quality=97,subsampling=0)
 def grey(path):
  a=Image.open(path).convert('RGBA');b=Image.new('L',a.size,175);b.paste(a.convert('L'),mask=a.getchannel('A'));return b.convert('RGB')
 a=grey(D.parent/'r08/reference-angle.png');b=grey(D/'nose.png')
 assert a.size==b.size
 g=pair('Round 8   /   approved study',a,'Round 11   /   paint in greyscale',b,1280,960)
 g.paste(g.crop((0,80,g.width,g.height)).convert("L").convert("RGB"),(0,80))
 g.save(D/'grey-comparison.jpg',quality=98,subsampling=0)
 before=pair('Round 10',full('../r10/nose'),'Round 11   /   hood cloth',full('nose'),1000,750)
 before.save(D/'cloth-comparison.jpg',quality=97,subsampling=0)
 blocks=[nose,before,g.resize((2014,808)),hero,rear,chase,straight,under]
 page=Image.new('RGB',(2094,210+sum(p.height+32 for p in blocks)),bg)
 label(page,44,38,'PHANTOM     /     ROUND 11',52,(237,249,251))
 label(page,45,123,f'{len(np.load(D / "mesh.npz")["T"]):,} triangles     /     Five tail strips and two moving hems     /     Four loose flames shown in position',30)
 y=193
 for p in blocks:page.paste(p,(40,y));y+=p.height+32
 page.save(D/'phantom-for-alan.jpg',quality=95,subsampling=0)
if __name__=='__main__':report()
