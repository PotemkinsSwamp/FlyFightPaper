from shape import *
from PIL import ImageFont,ImageOps
out=B/'r08'
art=Image.open(ART).convert('RGB')
def pic(n):return Image.open(out/(n+'.png')).convert('RGB')
def font(sz,b=False):return ImageFont.truetype('C:/Windows/Fonts/'+('segoeuib' if b else 'segoeui')+'.ttf',sz)
page=Image.new('RGB',(1800,2620),'#101e2a');d=ImageDraw.Draw(page)
def label(x,y,t,sz=30,c='#f5faff',bold=True):d.text((x,y),t,c,font(sz,bold),anchor='lt')
def box(im,x,y,w,h):page.paste(ImageOps.fit(im,(w,h),Image.Resampling.LANCZOS),(x,y))
label(42,35,'UFO   /   Round 8',48)
label(1110,48,f'{len(T):,} hull triangles     /     Two rear lights',29,'#8ae8c3')
for x,t in [(42,'Approved concept'),(912,'Blender model')]:label(x,119,t)
box(art,42,165,846,476);box(pic('hero'),912,165,846,476)
label(42,679,'Rear detail from the concept');label(912,679,'Model from above and behind')
box(art.crop((1130,605,1640,910)),42,726,846,504)
box(pic('concept-rear').crop((127,107,1373,850)),912,726,846,504)
label(42,1265,'Straight behind');label(912,1265,'Wing depth at the three measured cuts')
box(pic('back-straight'),42,1312,846,238)
for j,(a,b,c) in enumerate([('Cut','Target','Model'),('A     Inner wing','31','31.2'),('B     Middle','24','24.2'),('C     Outer wing','12','11.7')]):
 for x,t in zip([912,1335,1540],[a,b,c]):label(x,1319+j*48,t,28,'#8ae8c3' if not j else 'white',not j)
label(912,1523,'Same ruler as the drawing. Nose to tail measures 478.',25,'#bfd3df',False)
label(42,1587,'Chase camera');label(912,1587,'Underside')
box(pic('chase'),42,1634,846,476);box(pic('under'),912,1634,846,476)
label(42,2142,'Front view   /   Four recessed green domes')
box(pic('front'),42,2192,1716,386)

page.save(out/'ufo-for-alan.jpg',quality=96,subsampling=0)
# Outline on the untouched design, using the measured camera without rescaling.
R=np.array(DESIGN['rotation']);x,y,z=((V/L-DESIGN['at'])@R).T
xy=np.c_[836-DESIGN['f']*x/z,470.5+DESIGN['f']*y/z]
m=Image.new('1',art.size);dr=ImageDraw.Draw(m)
for t in xy[T]:dr.polygon(list(map(tuple,t)),1)
edge=nd.binary_dilation(m,iterations=2)^nd.binary_erosion(m)
art.paste('#ffac39',mask=Image.fromarray(edge));art.save(out/'design-overlay.jpg',quality=94)
page.crop((0,650,1800,1246)).save(out/'rear-comparison.jpg',quality=96,subsampling=0)
# Match the original two crops. Registration against the two full images
# gives a 1.241 scale and (864,-116) offset for the model on the page.
reference=B.parent/'review-top-closeup.jpg'
if reference.exists():
 source=Image.open(reference).convert('RGB')
else:
 source=Image.new('RGB',(2523,700),'#101e2a')
 source.paste(Image.open(ART).crop((480,170,1258,600)).resize((1268,700),Image.Resampling.LANCZOS),(0,0))
left=1280
source.paste(pic('hero').crop((335,94,1337,658)).resize((2523-left,700),Image.Resampling.LANCZOS),(left,0))
source.save(out/'review-top-closeup.jpg',quality=97,subsampling=0)

# Same reference dome Alan marked. Keep the lens and the surrounding lip in view.
page=Image.new('RGB',(1800,1306),'#101e2a');d=ImageDraw.Draw(page)
label(42,36,'UFO   /   Rear lights',45)
label(42,121,'Dome in the approved picture')
label(912,121,'Round 8   /   Rear light')
box(Image.open(ART).crop((1108,558,1320,690)),42,170,846,526)
box(pic('rear-lens'),912,170,846,526)
label(42,732,'Straight behind',29)
label(390,735,'Both lights sit inside the dark edge. The centre of each dome is flush with its ring.',25,'#bfd3df',False)
box(pic('back-straight'),42,783,1716,480)
page.save(out/'back-light-closeup.jpg',quality=97,subsampling=0)
