"""Review boards. All artwork is the source drawing or the plain paper render."""
from traced import *
from PIL import ImageFont
bg='#091e29';white='#f1f8f5';mint='#92f9c2';muted='#b4cbd0';gold='#ffe09a'
def start(w,h):
 global im,d
 im=Image.new('RGB',(w,h),bg);d=ImageDraw.Draw(im)
def label(x,y,t,n=26,c=white,b=False,anchor='lt'):
 f=ImageFont.truetype('C:/Windows/Fonts/segoeui'+('b' if b else '')+'.ttf',n)
 box=d.textbbox((x,y),t,font=f,anchor=anchor);assert box[0]>=0 and box[2]<im.width and box[3]<im.height,(t,box)
 d.text((x,y),t,font=f,fill=c,anchor=anchor)
def arrow(points,c=gold):
 x,y=points[-1];u,v=points[-2];a=math.atan2(y-v,x-u)
 for color,w in [(bg,8),(c,4)]:
  d.line(points,fill=color,width=w)
  for da in [-.46,.46]:d.line([(x,y),(x-19*math.cos(a+da),y-19*math.sin(a+da))],fill=color,width=w)
def block(x,y,title,lines):
 label(x,y,title,29,mint,True)
 for i,t in enumerate(lines):label(x,y+48+36*i,t,25)
def save(name):im.save(D/name,quality=95,subsampling=0)
start(1600,1540)
label(48,36,'PHANTOM     /     DESIGN D',22,mint,True)
label(48,83,'How much of the lantern should show?',48,white,True)
label(48,164,'Plain paper plane',28,white,True);label(822,164,'Approved rear drawing',28,white,True)
paper=Image.open(D/'paper.png').convert('RGBA');paper=paper.crop(paper.getbbox());paper.thumbnail((710,511))
sky=Image.new('RGB',(734,541),(144,204,254));sky.paste(paper,((734-paper.width)//2,(541-paper.height)//2),paper)
im.paste(sky,(48,211));im.paste(rear.resize((734,541),Image.Resampling.LANCZOS),(820,211))
label(48,775,'Same wingspan on the page. The paper plane is seen from about 37 degrees above, my estimate for the drawing.',24,muted)
label(48,853,'My proposal',35,white,True)
label(48,910,'Two straight bars run under the cloth. The torn edges decide how much of each bar you see.',28)
crop=(303,101,621,390);im.paste(rear.crop(crop).resize((572,520),Image.Resampling.LANCZOS),(514,980))
def at(x,y):return (514+round((x-303)*572/318),980+round((y-101)*520/289))
block(48,1005,'Two front tears',['One short glimpse of a bar','in each, with green light','showing on both sides.'])
arrow([(415,1050),(491,1050),at(439,156)])
block(48,1260,'Main opening',['Show most of the left bar','and about half of the right.','Keep the flame clear between','them. No crossbars.'])
arrow([(416,1291),(493,1291),at(441,290)])
block(1127,1005,'Right bar',['Let the cloth hide its ends.','Keep it thin and dark so the','flame stays brighter.'])
arrow([(1116,1134),(1080,1134),at(493,287)])
block(1127,1260,'Side and wing tears',['Show green light through','the holes. Keep the bars','hidden here.'])
arrow([(1116,1321),(1077,1321),at(540,309)])
arrow([(1116,1354),(1094,1354),(1068,1280),at(596,280)])
save('phantom-for-alan.jpg')
start(1600,1900)
label(48,36,'PHANTOM     /     MEASUREMENTS',22,mint,True)
label(48,81,'Size on the starter plane',46,white,True)
label(48,158,'The old sheet gives the body depth. Drawing D sets the cloth, openings and wing shape.',27,muted)
im.paste(rear,(22,241))
label(48,214,'Rear drawing',23,white,True)
def dim(a,b,t,xy):
 d.line([a,b],fill=gold,width=3)
 x,y=a;u,v=b
 for p,q in [a,b]:
  dx,dy=(0,10) if y==v else (10,0);d.line((p-dx,q-dy,p+dx,q+dy),fill=gold,width=3)
 label(*xy,t,23,gold,True)
dim((39,956),(941,956),'14.60 studs across',(392,970))
block(1000,243,'Overall size',['16.80 studs from nose to last strip','14.60 studs from tip to tip','1.92 studs at the deepest section'])
block(1000,445,'Tail limit',['12.76 studs of fixed body','4.04 studs of cloth past the body','4.25 studs allowed at most'])
block(1000,647,'Lantern proposal',['0.81 studs between bar centres','0.10 studs across each bar','About 1.2 studs across the opening','at its widest point'])
label(48,1041,'What moves',28,mint,True)
label(48,1092,'Five tail strips can sway, plus one long point on each wing. The hood stays tight over the spirit.',26)
label(48,1145,'Four loose flames would hover behind the two tips and either side of the tail. Smoke stays out of the model.',26)
label(48,1229,'The original drawing above still includes the extra top mounts and long, finely shredded edges.',24,muted)
label(48,1270,'The build would omit those mounts, shorten the tail to the limit above and use fewer, larger tears.',24,muted)
label(48,1360,'Opening sizes in the rear drawing',32,white,True)
label(48,1418,'These are lengths and widths on the picture. The slanted view shortens the apparent lengths.',24,muted)
im.paste(rear.crop((292,106,645,385)).resize((530,419)),(48,1460))
for i,(name,key) in enumerate([('Main tear','centre'),('Each front tear','fore'),('Side tear','flank'),('Each wing tear','wing slit')]):
 xs,ys=zip(*traces[key]);y=1480+70*i
 label(635,y,name,26,mint,True)
 label(942,y,f'{max(ys)-min(ys)} px long by {max(xs)-min(xs)} px wide',26)
label(635,1773,'Scale of this reading: 904 pixels across both wings.',24,muted)
label(635,1819,'The bar widths and cloth thickness are proposed build sizes.',24,muted)
save('measurements.jpg')
# Internal contour check at twice the working resolution.
im=rear.resize((1874,1380));d=ImageDraw.Draw(im)
for k,p in traces.items():
 for line in ([p,mirror(p)] if k not in ['centre','lap','long tail','flank','outer tail','middle tail','right outer tail','right middle tail'] else [p]):
  if 'spar' not in k:line=line+[line[0]]
  d.line([(2*x,2*y) for x,y in line],fill=gold,width=2)
im.save(D/'trace-check.png')
