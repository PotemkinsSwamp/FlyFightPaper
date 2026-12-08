"""Review pages from Blender renders. Keep concept and model at matched rear spans."""
from shape import *
from PIL import ImageOps
out=B/'r08';art=Image.open(B.parent/'edge/d/concept-d.png').convert('RGB')
ref=Image.open(B.parent/'edge/d/rear-rules.png').convert('RGB')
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
# Lens preview from visible emitted radiance only. Keep raw renders and maps intact.
def bloom(n):
 base=np.asarray(pic(n),np.float32)/255
 light=np.asarray(pic(n+'-emission'),np.float32)/255
 def linear(a):return np.where(a<=.04045,a/12.92,((a+.055)/1.055)**2.4)
 glow=linear(light)
 result=linear(base)
 for fraction,gain in [(.003,.41),(.011,.69),(.028,.42)]:
  radius=base.shape[1]*fraction
  result+=gain*nd.gaussian_filter(glow,(radius,radius,0),truncate=3)
 result=np.clip(result,0,1)
 encoded=np.where(result<=.0031308,12.92*result,1.055*result**(1/2.4)-.055)
 im=Image.fromarray(np.rint(encoded*255).astype('uint8'))
 im.save(out/(n+'-halo.png'))
 return im
def project(p,w,h):
 eye=np.array([5.6,0,2.94]);forward=np.array([.57,0,.03])-eye;forward/=np.linalg.norm(forward)
 right=np.array([0,1,0]);up=np.cross(right,forward);v=np.array(p)/556-eye
 return np.array([w/2,h/2])+w*210/36*np.array([v@right,-v@up])/(v@forward)
def match(im,crop):
 nose=project([-54,0,0],*im.size);tip=project([433,-SPAN/2,1],*im.size)
 scale=(nose[0]-tip[0])/892
 rect=(np.array(crop).reshape(2,2)-[940,69])*scale+nose
 x,y,u,v=rect.round().astype(int).ravel()
 pad=max(0,-x,-y,u-im.width,v-im.height)
 if pad:im=Image.fromarray(np.pad(np.asarray(im),((pad,pad),(pad,pad),(0,0)),mode='edge'))
 return im.crop((x+pad,y+pad,u+pad,v+pad))
from brightness import measure,sources
hero=bloom('hero');chase=bloom('chase')
old=Image.open(B/'r07/chase-halo.png').convert('RGB')
new(2200,3870)
text(44,32,'Crystal Jet   /   Round 8',50)
text(2156,47,'Rear brightness before the preview halo',31,cyan,True,'rt')
frame=(-92,-20,2042,1229)
padded=Image.fromarray(np.pad(np.asarray(ref),((20,89),(92,92),(0,0)),mode='edge'))
for x,title,im,path in [(44,'Chosen rear drawing',padded,sources[0]),(1122,'Round 8',match(pic('concept-rear'),frame),sources[2])]:
 text(x,130,title,38)
 box(im,x,195,1034,605)
 for j,(label,v) in enumerate(zip(['Average','Darkest tenth','Brightest tenth','Below 30'],measure(path))):
  centre=x+129+258*j
  text(centre,840,label,27,soft,False,'mt')
  text(centre,888,f'{v:.1f}'+('%' if j==3 else ''),42,cyan,True,'mt')
text(44,970,'Brightness runs from 0 to 255. The two tenth values are the cutoffs for the darkest and brightest 10% of non-sky pixels.',28,soft,False)
page.crop((0,0,2200,1040)).save(out/'rear-comparison.jpg',quality=98,subsampling=0)
text(44,1084,'Round 7 chase camera',36);text(1122,1084,'Round 8 chase camera',36)
box(old,44,1146,1034,582);box(chase,1122,1146,1034,582)
page.crop((0,1052,2200,1764)).save(out/'chase-comparison.jpg',quality=98,subsampling=0)
text(44,1792,'Chosen concept',36);text(1122,1792,'Round 8 with preview halo',36)
box(art,44,1854,1034,582);box(hero,1122,1854,1034,582)
page.crop((0,1764,2200,2470)).save(out/'hero-comparison.jpg',quality=98,subsampling=0)
text(44,2495,'Underside',36)
box(pic('under'),44,2557,2112,1265)
save('crystal-jet-for-alan')
