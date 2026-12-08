"""Companion dimensions and underside key. Run from this folder with python -B."""
import structure as s
from structure import txt,table,dot,path,dim,start,save,ink,grey,teal,red,cyan,lime,pink,tip,nose,rails,wing,HERE
import json

def details():
 start(1610,'Every shoulder, stair and fin','On the 480-unit ruler, measure back from the nose, out from the centre and up from the belly.')
 txt(65,205,'Body and nose stripe',32,ink,'lm')
 table(65,246,[96,175,130,130,155],[['Part','Back','Body width','Height','Stripe width']]+
       [[i,f'{a} to {b}',w,h,t or 'none'] for a,b,w,h,t,i in nose],50)
 txt(810,205,'Wing outline on either side',32,ink,'lm')
 # Intersect each band with the measured polygon, including the rear notch.
 rows=[]
 edges=list(zip(wing,wing[1:]+wing[:1]))
 bounds=sorted(set(o for o,a in wing))
 for l,r in zip(bounds,bounds[1:]):
  mid=(l+r)/2
  a,b=sorted(x for (u,x),(v,y) in edges if min(u,v)<mid<max(u,v))
  rows.append([f'{l} to {r}',a,b,b-a])
 table(810,246,[186,175,175,150],[['Out','Front at','Rear at','Depth']]+rows,50)
 txt(810,825,'Twin fins',32,ink,'lm')
 table(810,864,[102,190,140,140,114],[['Cap','Back','Out','Base','Peak']]+
       [[i,f'{a} to {b}','16 to 32',31,h] for a,b,h,i in rails],48)
 txt(65,1012,'Reading the steps',31,ink,'lm')
 for i,t in enumerate(['1 is the navy body under the stripe. The body widens at','116 and 163 before the stripe climbs again. The lime','section on step 8 stays level with the cyan just ahead.']):
  txt(65,1066+i*36,t,23,grey,'lm')
 for i,t in enumerate(['14 sits under each set of three caps. Each fin is 16 wide.','The middle pixel rises 16 above its neighbours. The last','31 units project past the centre of the tail.']):
  txt(810,1110+i*36,t,23,grey,'lm')
 txt(65,1270,'Squares and joins',32,ink,'lm')
 table(65,1310,[125,310,335,770],[['Part','Feature','Size','Placement'] ,
 [10,'Lime deck square','27 by 27','Centred at 358, just ahead of the drop at 373'],
 [11,'Pink wing, navy wall','32 thick','Starts 2 inside the body. Bottom at 16 and top at 48'],
 [12,'Pink tip','26 by 20 visible, 25 thick','Back 344 to 370, out 189 to 209. Top level with wing'],
 [13,'Lime wing square','31 by 31','Centred at 297.5 back and 68.5 out on each wing']],49)
 save('dimensions')
def underside():
 start(1220,'Underneath and straight behind','Parts 18 to 24 are suggestions. The reference leaves those faces mostly blank. These drawings show placement before any 3D work.')
 X=lambda a:80+1.7*a
 Y=lambda o:570+1.7*o
 def rect(a,b,l,r,c):s.d.rectangle((X(a),Y(l),X(b),Y(r)),fill=c)
 for k in [-1,1]:
  s.d.polygon([(X(a),Y(k*o)) for o,a in wing],fill=ink)
  rect(344,370,*sorted([189*k,209*k]),tip)
  rect(282.5,312.5,*sorted([53.5*k,83.5*k]),lime);dot(X(297.5),Y(k*68.5),21)
  rect(373,480,*sorted([16*k,32*k]),ink)
 for a,b,w,h,t,i in nose:rect(a,b,-w/2,w/2,cyan if i==2 else ink)
 for a,b,c,i in [(110,240,cyan,22),(240,292,lime,23),(292,421,cyan,24)]:
  rect(a,b,-7,7,c);dot(X((a+b)/2),Y(0),i)
 txt(1050,255,'Belly',32,ink,'lm')
 table(1050,298,[84,210,224],[['Part','Size','Back'],[21,'30 square, pair','282.5 to 312.5'],[22,'130 by 14','110 to 240'],[23,'52 by 14','240 to 292'],[24,'129 by 14','292 to 421']],52)
 txt(1050,640,'Rear squares',32,ink,'lm')
 table(1050,680,[84,210,224],[['Part','Across','Rear face'],[18,'24 left',432],[19,'Centre',449],[20,'24 right',432]],52)
 txt(1050,936,'Each square is 15 across, centred 18 above',23,grey,'lm')
 txt(1050,974,'the belly. The middle sits 17 farther back.',23,grey,'lm')
 def rear(l,r,b,t,c):s.d.rectangle((490+2*l,1140-2*t,490+2*r,1140-2*b),fill=c)
 rear(-209,209,23,48,tip);rear(-189,189,16,48,ink);rear(-189,189,45,48,pink)
 rear(-39,39,0,70,'#31426d');rear(-17,17,64,70,cyan)
 for x in [-24,24]:
  rear(x-8,x+8,31,70,ink);rear(x-8,x+8,63,70,cyan);rear(x-8,x+8,47,54,cyan)
 for x,c,i in [(-24,lime,18),(0,cyan,19),(24,tip,20)]:
  rear(x-7.5,x+7.5,10.5,25.5,c);path([(490+2*x,1122),(490+4*x,1174)],grey,2);dot(490+4*x,1175,i)
 save('underside')
if __name__=='__main__':
 s.compare();s.plan();details();underside()
 data=dict(status='Proposed, awaiting Alan. Replaces preliminary dimensions only if accepted.',length=480,
  body_columns='start, end, width, height, stripe width, part',body=nose,
  wing_columns='out, back',wing=wing,rail_columns='start, end, height, cap',rails=rails,
  art_corners=s.art.tolist(),local_square_coordinates=s.uv.round(4).tolist())
 (HERE/'proposal-dimensions.json').write_text(json.dumps(data,indent=2)+'\n')
