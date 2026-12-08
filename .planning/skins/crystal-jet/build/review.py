"""Review pages from Blender renders. Keep concept and model at matched rear spans."""
from shape import *
from PIL import ImageOps
out=B/'r05';art=Image.open(ART).convert('RGB')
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
hero=bloom('hero');chase=bloom('chase');rear=bloom('concept-rear')
def old(n):return Image.open(B/'r01'/(n+'.png')).convert('RGB')
new(2640,1420)
text(42,32,'Crystal Jet   /   Round 5',48)
text(2598,44,'Opaque shell     /     Glow preview',32,cyan,True,'rt')
for j,(title,im,label,lower) in enumerate([
 ('Approved painting',art,'Rear detail from the painting',art.crop((1090,548,1636,920))),
 ('Round 1',old('hero'),'Round 1 chase camera',old('chase')),
 ('Round 5',hero,'Round 5 chase camera',chase)]):
 x=42+862*j;text(x,125,title,36);box(im,x,183,832,468);text(x,710,label,33)
 if j==0:
  panel=Image.new('RGB',(832,510),bg);fit=ImageOps.contain(lower,panel.size,Image.Resampling.LANCZOS)
  panel.paste(fit,((832-fit.width)//2,0));box(panel,x,770,832,510)
 else:box(lower,x,791,832,468)
text(42,1332,'Only round 5 has the preview halo. It follows the visible glow map. Roblox brightness may differ.',30,soft,False)
save('crystal-jet-for-alan')
new(1800,1370)
for j,(label,h,c) in enumerate([('Round 5 without halo',pic('hero'),pic('chase')),('Round 5 with halo',hero,chase)]):
 x=42+j*870;text(x,42,label,37);box(h,x,114,846,476);box(c,x,644,846,476)
text(42,1190,'Same paint, lighting and camera on both sides.',35,cyan)
text(42,1260,'The halo is a preview effect. The colour and glow pictures stay separate.',29,soft,False)
save('halo-comparison')
new(1800,690)
text(42,32,'Approved rear detail');text(912,32,'Round 5 with halo')
box(art.crop((1090,548,1636,920)),42,82,846,576)
box(rear.crop((67,26,1332,888)),912,82,846,576)
save('rear-comparison')
