"""Review pages from Blender renders. Keep concept and model at matched rear spans."""
from shape import *
from PIL import ImageOps
out=B/'r02';art=Image.open(ART).convert('RGB')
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
new(1800,2340)
text(42,37,'Crystal Jet   /   Round 2',48)
text(1270,49,f'{len(T)} triangles     /     11 pieces',29,cyan)
text(42,125,'Approved painting');text(912,125,'Blender model')
box(art,42,174,846,476);box(pic('hero'),912,174,846,476)
text(42,692,'Approved rear detail');text(912,692,'Model at the same angle')
box(art.crop((1090,548,1636,920)),42,743,846,576)
box(pic('concept-rear').crop((67,26,1332,888)),912,743,846,576)
page.crop((0,664,1800,1350)).save(out/'rear-comparison.jpg',quality=97,subsampling=0)
text(42,1354,'The wider spike spacing follows the rear drawing. The four attachment points are empty in this review.',28,soft,False)
text(42,1431,'Chase camera');text(912,1431,'Underside')
box(pic('chase'),42,1482,846,476);box(pic('under'),912,1482,846,476)
text(42,1995,'Straight behind');text(912,1995,'Side profile')
box(pic('back-straight'),42,2046,846,219);box(pic('side'),912,2046,846,219)
save('crystal-jet-for-alan')
new(1800,1200)
text(42,37,'Crystal Jet   /   Built measurements',45)
text(42,109,'One ruler for every view. The nose is at 0 and the two crystal tips end at 556.',29,soft,False)
box(pic('top'),42,178,1100,935)
for j,(x,y,title,desc) in enumerate([
 (112,0,'Blade and core','Inside prism, 474 long and 43 wide.'),
 (230,0,'First crystal','108 long. Its ridge rises to 46.'),
 (285,0,'Middle crystal','108 long. Its ridge rises to 52.'),
 (389,0,'Rear crystal','171 long. Its ridge rises to 54.'),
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
# Close views retain the actual cameras. The reference column is detail guidance.
new(1440,2480)
text(35,33,'Reference details',34);text(735,33,'Separate parts on the hull',34)
for j,(n,title,crop) in enumerate([('core','Sapphire body',(182,250,1050,770)),('wings','Wing facets',(672,285,1550,805)),('ridge','Three low crystals',(491,135,1110,504)),('spikes','Twin tail points',(1258,710,1469,906)),('outlet','Recessed centre',(1305,800,1420,873))]):
 y=100+j*470;text(35,y,title,25,cyan)
 box(art.crop(crop),35,y+42,670,401);box(Image.open(out/n/'detail.png'),735,y+42,670,401)
save('parts')

new(1800,690)
text(42,28,'Round 1');text(912,28,'Round 2')
for x,im in [(42,Image.open(B/'r01/concept-rear.png')),(912,pic('concept-rear'))]:
 box(im.crop((67,26,1332,888)),x,80,846,576)
save('rounds')
new(1800,606)
text(42,30,'Outer shell with the inner prism hidden')
text(912,30,'Same shell with the blue prism visible')
box(pic('shell'),42,90,846,476);box(pic('hero'),912,90,846,476)
save('inside')
