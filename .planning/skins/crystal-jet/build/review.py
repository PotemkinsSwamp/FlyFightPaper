"""Review pages from Blender renders. Keep concept and model at matched rear spans."""
from shape import *
from PIL import ImageOps
out=B/'r09';art=Image.open(B.parent/'edge/d/concept-d.png').convert('RGB')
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
# Register both pictures before applying the same blur to each.
from PIL import ImageFilter
frame=(-92,-20,2042,1229)
reference=Image.fromarray(np.pad(np.asarray(ref),((20,89),(92,92),(0,0)),mode='edge'))
raw=pic('concept-rear')
model=match(raw,frame).resize(reference.size,Image.Resampling.LANCZOS)
sigma=.03*reference.width
blurred=[im.filter(ImageFilter.GaussianBlur(sigma)) for im in (reference,model)]
crop=(10,325,880,955)
wing=[ref.crop(crop),match(raw,crop)]
def pair(title,left,right,ims,filename,height):
 new(2200,height+212)
 text(44,30,title,43)
 for x,label,im in zip([44,1122],[left,right],ims):
  text(x,107,label,32,cyan);box(im,x,162,1034,height)
 save(filename)
pair('Crystal Jet   /   Rear view','Chosen drawing','Round 9',[reference,model],'rear-comparison',605)
pair('Blur test   /   3% of image width','Chosen drawing','Round 9',blurred,'blur-comparison',605)
pair('Left wing   /   Same crop and scale','Chosen drawing','Round 9',wing,'wing-comparison',749)
if 'rear' in sys.argv:sys.exit()
chase=bloom('chase');bloom('hero')
old=Image.open(B/'r08/chase-halo.png').convert('RGB')
pair('Chase camera   /   Preview glow','Round 8','Round 9',[old,chase],'chase-comparison',582)
new(2200,3450)
y=0
for n in ['rear','blur','wing','chase']:
 im=Image.open(out/(n+'-comparison.jpg'));page.paste(im,(0,y));y+=im.height-28
page=page.crop((0,0,2200,y+28))
save('crystal-jet-for-alan')
