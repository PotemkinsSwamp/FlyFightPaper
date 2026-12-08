"""One approval page. The lower drawings are dimensioned proposals, not renders."""
from traced import *
from math import hypot
art=Image.open(ART).convert('RGB');sheet=Image.open(SHEET).convert('RGB')
page=Image.new('RGB',(1800,2130),'#101d31');d=ImageDraw.Draw(page)
white='#f2f6ff';cyan='#77edff';muted='#c3d3eb';gold='#ffce64';ink='#101d31'
def txt(x,y,t,size=29,c=white,b=False,anchor='lt'):
 f=ImageFont.truetype('C:/Windows/Fonts/'+('segoeuib' if b else 'segoeui')+'.ttf',size)
 box=d.textbbox((x,y),t,font=f,anchor=anchor);assert box[0]>=0 and box[2]<1800 and box[3]<2130,(t,box)
 d.text((x,y),t,c,font=f,anchor=anchor)
def crop(im,box,x,y,w,h):
 page.paste(im.crop(box).resize((w,h),Image.Resampling.LANCZOS),(x,y))
def arrow(a,b):
 x,y=a;u,v=b;l=hypot(u-x,v-y);p=(u-x)/l;q=(v-y)/l
 for c,w,h in [(ink,11,26),(gold,5,20)]:
  d.line([a,(u-p*12,v-q*12)],c,w)
  d.polygon([(u,v),(u-p*h-q*h*.47,v-q*h+p*h*.47),(u-p*h+q*h*.47,v-q*h-p*h*.47)],c)
def tag(x,y,t):
 f=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',26);w=d.textlength(t,font=f)
 d.rounded_rectangle((x-w/2-17,y-26,x+w/2+17,y+26),9,fill=ink)
 txt(x,y,t,26,white,True,'mm')
txt(44,37,'Crystal Jet   /   Shape review',49,white,True)
txt(44,111,'The two approved views disagree on the tail. I recommend the wider spread shown from behind.',31,muted)
crop(art,(125,105,1585,815),44,179,1100,535)
crop(art,(1095,555,1630,915),1168,179,588,396)
# Identify the actual painted ridges and tips. Keep labels off the details.
for x,y in [(701,314),(809,260),(949,230)]:
 arrow((478,236),(44+(x-125)*1100/1460,179+(y-105)*535/710-8))
tag(478,219,'Three low ridges?')
arrow((989,362),(884,279));tag(1000,389,'Close tips')
arrow((1276,529),(1370,548));arrow((1648,529),(1554,548))
tag(1276,501,'Wide');tag(1648,501,'Wide')
arrow((1562,430),(1493,483));tag(1616,408,'Blue rim')
txt(44,747,'Large painting',34,white,True)
txt(44,801,'I read the violet shapes as three overlapping crystals along the body.',28,muted)
txt(44,844,'The last forms the long centre point above the blue light.',28,muted)
txt(1168,608,'Approved rear detail',34,white,True)
txt(1168,665,'The tips are 31% of the wingspan apart.',27,muted)
txt(1168,707,'The sheet gives only 15%.',27,muted)
txt(1168,761,'The blue rim is about 11% of the span.',27,muted)
txt(1168,803,'The sheet leaves it out entirely.',27,muted)
d.line((44,916,1756,916),'#415471',2)
txt(44,955,'Proposed measurements',39,white,True)
txt(44,1019,'The full length is 556 drawing units. At the starter plane size, that gives 16.8 studs long by 14.6 across.',28,muted)
def poly(p,fill,edge='#a99fff'):
 d.polygon(p,fill);d.line(p+p[:1],edge,3)
def dim(a,b,t,where):
 d.line([a,b],cyan,2)
 for x,y in [a,b]:
  if a[0]==b[0]:d.line((x-8,y,x+8,y),cyan,2)
  else:d.line((x,y-8,x,y+8),cyan,2)
 txt(*where,t,24,cyan,True,'mm')
X=lambda x:110+1.36*x
Y=lambda y:1451+1.36*y
for s in [-1,1]:
 poly([(X(x),Y(s*y)) for x,y in WING],'#343d98')
 d.line([(X(211),Y(s*46)),(X(433),Y(s*SPAN/2))],cyan,2)
poly([(X(x),Y(s*w)) for s,rows in [(1,BODY),(-1,BODY[::-1])] for x,w,h,l in rows],'#263d83')
d.line((X(0),Y(0),X(482),Y(0)),cyan,4)
for s in [-1,1]:
 poly([(X(x),Y(s*(c+k*w))) for k,rows in [(1,SPIKE),(-1,SPIKE[::-1])] for x,c,w,h,l in rows],'#653bbb')
for rows in BACK:
 poly([(X(x),Y(s*w)) for s,rr in [(1,rows),(-1,rows[::-1])] for x,w,h,l in rr],'#7048cc')
 d.line((X(rows[0][0]),Y(0),X(rows[-1][0]),Y(0)),'#e0beff',2)
d.rectangle((X(480),Y(-26),X(485),Y(26)),fill=cyan)
for s in [-1,1]:
 d.line((X(556),Y(s*74.5),952,Y(s*74.5)),'#536782',1)
dim((947,Y(-74.5)),(947,Y(74.5)),'149',(995,1451))
dim((X(0),1822),(X(556),1822),'556 nose to spike tips',(480,1855))
dim((74,Y(-SPAN/2)),(74,Y(SPAN/2)),'483 across',(181,1160))
for y in [-SPAN/2,SPAN/2]:d.line((83,Y(y),X(433),Y(y)),'#536782',1)
txt(1065,1110,'Tail spread    /    Moderate',32,white,True)
txt(1065,1164,'Use the rear drawing. Set the tips 149 apart',28,muted)
txt(1065,1207,'and 71 past the centre. Keep them low.',28,muted)
txt(1065,1300,'Centre light    /    Straightforward',32,white,True)
txt(1065,1354,'End the body in a blue eight-sided rim, 52',28,muted)
txt(1065,1397,'across, with a recessed cyan centre 34 across.',28,muted)
txt(1065,1490,'Back crystals    /    Moderate',32,white,True)
txt(1065,1544,'Use three overlapping stones. Their highest',28,muted)
txt(1065,1587,'points sit 46, 52 and 54 above the nose.',28,muted)
txt(1065,1630,'Keep the wings clean and sharply pointed.',28,muted)
txt(1065,1723,'Finish',32,white,True)
txt(1065,1777,'Broad violet and sapphire facets with a cyan',28,muted)
txt(1065,1820,'core visible through the sides. No added fins.',28,muted)
txt(44,1920,'Side profile',27,white,True)
Z=lambda z:2037-z*1.36
poly([(X(x),Z(h)) for x,w,h,l in BODY]+[(X(x),Z(l)) for x,w,h,l in BODY[::-1]],'#263d83')
for rows in BACK:poly([(X(x),Z(h)) for x,w,h,l in rows]+[(X(x),Z(l)) for x,w,h,l in rows[::-1]],'#7048cc')
poly([(X(x),Z(h)) for x,c,w,h,l in SPIKE]+[(X(x),Z(l)) for x,c,w,h,l in SPIKE[::-1]],'#653bbb')
d.line((X(0),Z(0),X(482),Z(6)),cyan,3)
d.rectangle((X(474),Z(23),X(485),Z(-17)),fill='#325fd7',outline=cyan,width=2)
txt(1065,1955,'Proposed height    /    71',31,cyan,True)
txt(1065,2010,'The spikes finish only 5 above the nose.',28,muted)
txt(1065,2053,'These are measured sketches for approval.',28,muted)
page.save(HERE/'crystal-jet-for-alan.jpg',quality=96,subsampling=0)
