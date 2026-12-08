"""Review an existing round against the original sheet and Alan's pre-build plan."""
from make_spec import *
from traced import ART,SHEET
from PIL import ImageDraw,ImageFont
from scipy import ndimage as nd
r=B/sys.argv[1]
plan=json.loads((M/'proposal-dimensions.json').read_text())
def mask(im):return np.asarray(im.convert('L'))<128
def tight(m):
 y,x=np.nonzero(m);return Image.fromarray(m[y.min():y.max()+1,x.min():x.max()+1])
def compare(label,a,b):
 a,b=map(mask,[a.convert('L').point(lambda x:255-x),b.convert('L').point(lambda x:255-x)])
 print(label,round((a&b).sum()/(a|b).sum(),4))
 pic=np.full((*a.shape,3),248,np.uint8);pic[a&b]=[74,91,111];pic[a&~b]=[232,81,37];pic[b&~a]=[26,145,219]
 Image.fromarray(pic).save(r/(label+'.png'))
for view in ['top','side']:
 top=view=='top';h=418 if top else 70
 ref=Image.new('1',(961,2*h+1));d=ImageDraw.Draw(ref)
 def box(a,b,l,u):d.rectangle((2*a,2*l,2*b,2*u),fill=1)
 for a,b,w,z,t,i in plan['body']:
  if top:box(a,b,209-w/2,209+w/2)
  else:box(a,b,70-z,70)
 for a,b,z,i in plan['rails']:
  if top:
   for l in [177,225]:box(a,b,l,l+16)
  else:box(a,b,70-z,39)
 if top:
  for k in [-1,1]:d.polygon([(2*x,418+2*k*o) for o,x in plan['wing']],fill=1)
 else:box(249,362,22,54);box(344,370,22,47)
 sil=tight(mask(Image.open(r/('sil-'+view+'.png'))))
 # Align by nose and keel. Allow the actual 0.7 protrusions on both faces.
 actual=Image.new('1',(961,841 if top else 147))
 actual.paste(sil.resize((961,837 if top else 144),Image.Resampling.NEAREST),(0,2 if top else 1))
 target=Image.new('1',actual.size);target.paste(ref,(0,2 if top else 2))
 compare('approved-'+view,target,actual)
 raw=sheet_tools._mask(Image.open(SHEET).crop(mp['crops'][view]),halo=2)
 src=tight(raw);canvas=Image.new('1',(1040,960));other=canvas.copy()
 src=src.resize((961,round(961*src.height/src.width)),Image.Resampling.NEAREST)
 canvas.paste(src,(30,(960-src.height)//2 if top else 700-src.height))
 other.paste(actual,(30,(960-actual.height)//2 if top else 700-actual.height))
 compare('sheet-'+view,canvas,other)
m=np.load(r/'mesh.npz');v=m['V']*480;ids=np.zeros(len(v),int);ids[m['T']]=m['map'][m['part']][:,None]
print('bounds',v.min(0),v.max(0));assert v[ids==14].max(0)[2]<70.01
assert abs(v[ids==16,2].max()-v[ids==9,2].max())<.01
for x,y,z in json.loads((r/'spec.json').read_text())['mounts']:
 # Check the entire square against each intersected wing band and the raised belly tile.
 for u in np.arange(abs(y)-15,abs(y)+15.01,.25):
  p=plan['wing'];a,b=sorted(t for (l,t),(h0,_) in zip(p,p[1:]+p[:1]) if min(l,h0)<=u<max(l,h0))
  assert a<=x-15 and x+15<=b
 assert x+15<282.5 or abs(y)-15>83.5
a=Image.open(ART).convert('RGB');b=Image.open(r/'hero.png').convert('RGB')
for name,p,q in [('cyan',(904,304),(847,290)),('lime',(1037,410),(1040,421)),('pink',(1038,376),(1120,394)),('navy',(842,401),(842,374)),('tip',(1545,460),(1540,481))]:
 def sample(im,xy):
  x,y=xy;return np.median(np.asarray(im)[y-5:y+6,x-5:x+6],axis=(0,1)).astype(int)
 print(name,sample(a,p),sample(b,q))
page=Image.new('RGB',(2040,1580),'#f3f6fa');d=ImageDraw.Draw(page)
def title(x,y,t,n=32):
 d.text((x,y),t,font=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',n),fill='#14213b',anchor='lm')
def put(im,x,y,w,h):
 page.paste(im.resize((w,h),Image.Resampling.LANCZOS),(x,y))
title(50,55,'Pixel Invader',47);title(1600,55,'First Blender build',31)
title(50,129,'Approved design');title(1030,129,'Model at the same angle')
put(a,50,165,960,540);put(b,1030,165,960,540)
title(50,763,'Chase camera');title(1030,763,'Underneath')
put(Image.open(r/'chase.png'),50,800,960,540)
put(Image.open(r/'under.png').crop((90,0,1270,900)),1030,800,960,732)
title(50,1388,'Straight behind')
put(Image.open(r/'back-straight.png'),530,1352,480,134)
title(50,1460,'Both fins stay level with the ridge.',24)
title(50,1500,'Only the centre light shows in flight.',24)
page.save(r/'pixel-invader-for-alan.jpg',quality=96,subsampling=0)
