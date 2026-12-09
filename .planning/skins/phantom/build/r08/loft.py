"""Mirrored cloth layers. Each row runs around a closed cross section."""
import numpy as np
outline={226*float(k):v for k,v in json.loads((D/'outline.json').read_text()).items()}
def size(x):return [float(np.interp(x,[0,*outline],[0,*[p[j] for p in outline.values()]])) for j in range(3)]
X=[0,24,55,77,92,104,115,121,128,136,144,152,159,165,172,180,193,210,226]
# Four measured curves in each half, in outward and upward drawing units.
upper=[(0,0),(3.6,1.9),(7.9,4.1),(11.8,6.9),(14,9.6),(17.6,12.2),(20.8,14.6),(21.6,16.6),(22.8,18.4),(24,19.9),(25.7,20.4),(28,20.1),(30.6,19.3),(33.1,18.6),(36.3,18.9),(39,21),(45,23),(54,18),(66,11.6)]
lower=[(0,0),(3.1,1.4),(7,3.2),(10.7,5.6),(13,8.3),(16.6,10.7),(20,13),(23.6,10.2),(27.1,7.2),(30.7,5.9),(33.7,6.5),(35.8,9),(36.6,12.8),(35.5,16.2),(35,17.4),(38,19),(44,20),(53,15),(65,10.5)]
hem=[(0,0),(5.8,-.4),(13,-1),(18.2,-1.7),(21.3,-2.4),(24.1,-3.2),(26.7,-4.1),(28,-4.7),(29.6,-5.2),(32.2,-5.4),(34.4,-5.1),(36.7,-4.4),(38.5,-3.6),(40.4,-2.8),(42.4,-2.2),(44.7,-1),(49,1),(57,2),(67,3.4)]
def spread(x):return max(0,1-((x-140)/25)**2)
upper=[(u-5.9*spread(x),h-.4*spread(x)) for x,(u,h) in zip(X,upper)]
lower=[(u+1.1*spread(x),h+2.4*spread(x)) for x,(u,h) in zip(X,lower)]
def interp(x,q):return tuple(float(np.interp(x,X,col)) for col in zip(*q))
def solid(name,rows,mat):
 p=[];f=[];rings=[]
 for x,section in rows:
  ring=[]
  for y,z in section:
   point=(x,float(y),float(z))
   if point not in p:p.append(point)
   ring.append(p.index(point))
  rings.append(ring)
 def face(seq):
  a=list(dict.fromkeys(seq))
  if len(a)>2:f.append(a)
 for a,b in zip(rings,rings[1:]):
  for i in range(len(a)):
   j=(i+1)%len(a);face([a[i],b[i],b[j]]);face([a[i],b[j],a[j]])
 face(rings[0]);face(rings[-1])
 return mesh(name,p,f,mat)
def base(x):
 w,t,b=size(x);k=min(1,x/100);u,h=interp(x,hem)
 # The lower cloth catches light below the overlapping long hem.
 inner=(.34-.23*spread(x))*w
 seat=3.2*max(0,(x-187)/39)
 return [(0,.58*t),(inner,.22*t),(inner+.09*w,-.21*b),(.77*w,h-2*k+seat),(w,h-3.3*k),(0,-b),(-w,h-3.3*k),(-.77*w,h-2*k+seat),(-inner-.09*w,-.21*b),(-inner,.22*t)]
def roof(x):
 w,t,b=size(x);u,h=interp(x,upper);k=min(1,x/100)
 inner=(.38-.27*spread(x))*w
 side=[(.47*u,.55*t+.45*h),(.82*u,.18*t+.82*h+1.35*k),(u,h),(u-.38*k,h-1.28*k),(inner,h-5.2*k)]
 return [(0,t)]+side+[(0,.49*t)]+[(-y,z) for y,z in side[::-1]]
def band(x):
 w,t,b=size(x);u,h=interp(x,lower);v,g=interp(x,hem);k=min(1,x/100)
 if x==0:return [(0,0)]*15
 # Shape the short diagonal creases in the continuous cloth. Each broad slope
 # rises to a crest and returns sharply to the underlying surface.
 def ease(x,a,b):return max(0,min(1,(x-a)/(b-a)))
 def envelope(x,a,b):return math.sin(math.pi*ease(x,a,b))
 inner=x<135
 if inner:
  f=.63-.51*ease(x,96,114);height=2.0*envelope(x,96,114)
 else:
  f=.54-.46*ease(x,159,178);height=2.7*envelope(x,159,178)
 f2=f+.28
 height2=1.85*envelope(x,167,190)
 def pt(t,lift):
  return (u+(v-u)*t+1.3*k*4*t*(1-t)+lift,h+(g-h)*t)
 f2=min(.95,f2)
 return [pt(0,0),pt(f*.36,.12*height),pt(f-.018,height),pt(f+.018,-.18*height),
         pt(f+.08,-.10*height),pt((f+.08+f2)/2,.28*height2),pt(f2-.016,height2),
         pt(f2+.016,-.18*height2),pt(f2+.036,0),pt(1,0),
         (v-1.2*k,g-.35*k),(.44*w,g-2*k),((.42-.31*spread(x))*w,h-3.9*k),(u-1.5*k,h-.25*k),(u-.6*k,h-.12*k)]
def mirror(q,sign):return [(sign*u,h) for u,h in q]
cloth=solid('Lower shroud',[(x,base(x)) for x in X],grey)
solid('Centre fold',[(x,roof(x)) for x in X],grey)
for sign,side in [(-1,'Near'),(1,'Far')]:
 solid(side+' lower fold',[(x,mirror(band(x),sign)) for x in sorted(X+[96,100,108,112,114,162,168,175,178,184,190])],grey)
 # One recessed light between the two fabric edges. Its ends disappear under the overlap.
 rows=[]
 for x in [115,121,128,136,144,152,159,165]:
  u,h=interp(x,upper);v,g=interp(x,lower)
  t=spread(x)
  a=u-2.2+2.3*t;c=h-2.2-3.7*t;d=max(a+.6,v-3.5-3.3*t);e=min(c-.6,g+1.1+1.8*t)
  rows.append((x,mirror([(a,c),(d,e),(d-1.6,e-.6),(a-1.6,c-.6)],sign)))
 solid(side+' spirit',rows,green)
(D/'folds.json').write_text(json.dumps(dict(x=X,upper=upper,lower=lower,hem=hem),indent=2))
