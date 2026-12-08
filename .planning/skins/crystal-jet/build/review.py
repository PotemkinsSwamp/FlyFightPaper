"""Review pages from Blender renders. Keep concept and model at matched rear spans."""
from shape import *
from PIL import ImageOps
out=B/'r06';art=Image.open(B.parent/'edge/d/concept-d.png').convert('RGB')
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
 eye=np.array([5.6,0,3.36]);forward=np.array([.57,0,.03])-eye;forward/=np.linalg.norm(forward)
 right=np.array([0,1,0]);up=np.cross(right,forward);v=np.array(p)/556-eye
 return np.array([w/2,h/2])+w*210/36*np.array([v@right,-v@up])/(v@forward)
def match(im,crop):
 nose=project([0,0,0],*im.size);tip=project([433,-SPAN/2,1],*im.size)
 scale=(nose[0]-tip[0])/892
 rect=(np.array(crop).reshape(2,2)-[940,69])*scale+nose
 x,y,u,v=rect.round().astype(int).ravel()
 pad=max(0,-x,-y,u-im.width,v-im.height)
 if pad:im=Image.fromarray(np.pad(np.asarray(im),((pad,pad),(pad,pad),(0,0)),mode='edge'))
 return im.crop((x+pad,y+pad,u+pad,v+pad))
if 'wing' in sys.argv:
 crop=(10,325,880,955)
 new(1820,776)
 text(36,35,'Chosen rear drawing',36);text(932,35,'Left wing alone',36)
 box(ref.crop(crop),36,109,852,617);box(match(pic('wing-alone'),crop),932,109,852,617)
 save('wing-comparison');sys.exit()
hero=bloom('hero');rear=bloom('concept-rear');chase=bloom('chase')
old=Image.open(B/'r05/chase-halo.png').convert('RGB')
new(2200,2920)
text(44,34,'Crystal Jet   /   Round 6',50)
text(2156,47,f'{len(T):,} triangles     /     4 objects',32,cyan,True,'rt')
text(44,132,'Chosen rear drawing',36);text(1122,132,'Round 6 at the same angle',36)
# Equal margins preserve the common scale and leave room for the longer tail tips.
frame=(-92,-20,2042,1229)
padded=Image.fromarray(np.pad(np.asarray(ref),((20,89),(92,92),(0,0)),mode='edge'))
box(padded,44,193,1034,605);box(match(rear,frame),1122,193,1034,605)
page.crop((0,105,2200,832)).save(out/'rear-comparison.jpg',quality=98,subsampling=0)
text(44,854,'Chosen concept',36);text(1122,854,'Round 6 with loose crystals',36)
box(art,44,915,1034,582);box(hero,1122,915,1034,582)
text(44,1553,'Round 5 chase camera',36);text(1122,1553,'Round 6 chase camera',36)
box(old,44,1614,1034,582);box(chase,1122,1614,1034,582)
text(44,2252,'Underside',36);text(1122,2252,'Straight behind',36)
box(pic('under'),44,2313,1034,548);box(pic('back-straight'),1122,2313,1034,269)
text(1122,2642,'Six loose crystals are shown at their hover points.',29,cyan)
text(1122,2705,'The plane and the loose crystal are separate models.',28,soft,False)
text(1122,2760,'The glow is a preview. Nothing is animated.',28,soft,False)
save('crystal-jet-for-alan')
