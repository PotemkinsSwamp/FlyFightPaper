from shape import *
from PIL import ImageFont,ImageOps
out=B/'r01'
art=Image.open(ART).convert('RGB')
def pic(n):return Image.open(out/(n+'.png')).convert('RGB')
def font(sz,b=False):return ImageFont.truetype('C:/Windows/Fonts/'+('segoeuib' if b else 'segoeui')+'.ttf',sz)
page=Image.new('RGB',(1800,2200),'#101e2a');d=ImageDraw.Draw(page)
def label(x,y,t,sz=30,c='#f5faff',bold=True):d.text((x,y),t,c,font(sz,bold),anchor='lt')
def box(im,x,y,w,h):page.paste(ImageOps.fit(im,(w,h),Image.Resampling.LANCZOS),(x,y))
label(42,35,'UFO   /   First model',48)
label(1270,48,'3,594 triangles     /     50 pieces',29,'#8ae8c3')
for x,t in [(42,'Approved concept'),(912,'Blender model')]:label(x,119,t)
box(art,42,165,846,476);box(pic('hero'),912,165,846,476)
label(42,679,'Rear detail from the concept');label(912,679,'Model from the same rear angle')
box(art.crop((1130,605,1640,910)),42,726,846,504)
box(pic('concept-rear').crop((127,107,1373,850)),912,726,846,504)
label(42,1265,'Straight behind');label(912,1265,'Wing depth from root to tip')
box(pic('back-straight'),42,1312,846,238)
for j,(a,b,c) in enumerate([('Cut','Target','Model'),('A     Inner wing','31','31.2'),('B     Middle','24','24.2'),('C     Outer wing','12','11.7')]):
 for x,t in zip([912,1335,1540],[a,b,c]):label(x,1319+j*48,t,28,'#8ae8c3' if not j else 'white',not j)
label(912,1523,'Same ruler as the drawing. Nose to tail measures 478.',25,'#bfd3df',False)
label(42,1587,'Chase camera');label(912,1587,'Underside')
box(pic('chase'),42,1634,846,476);box(pic('under'),912,1634,846,476)
label(42,2142,'The four recesses are empty for review. The green domes and flight effects are separate from the hull.',26,'#bfd3df',False)
page.save(out/'ufo-for-alan.jpg',quality=96,subsampling=0)
# Outline on the untouched design, using the measured camera without rescaling.
R=np.array(DESIGN['rotation']);x,y,z=((V/L-DESIGN['at'])@R).T
xy=np.c_[836-DESIGN['f']*x/z,470.5+DESIGN['f']*y/z]
m=Image.new('1',art.size);dr=ImageDraw.Draw(m)
for t in xy[T]:dr.polygon(list(map(tuple,t)),1)
edge=nd.binary_dilation(m,iterations=2)^nd.binary_erosion(m)
art.paste('#ffac39',mask=Image.fromarray(edge));art.save(out/'design-overlay.jpg',quality=94)
page.crop((0,650,1800,1246)).save(out/'rear-comparison.jpg',quality=96,subsampling=0)
