"""Bake continuous cloth folds, crevice shade and green light in aircraft coordinates."""
from shape import *
import xatlas,cv2,shapely
from scipy.interpolate import PchipInterpolator
from PIL import Image
from scipy.ndimage import distance_transform_edt
def clamp(x):return np.clip(x,0,1)
def mix(a,b,t):return np.asarray(a)+(np.asarray(b)-a)*clamp(t)[:,None]
def ga(x):return np.exp(-x*x)
def dist(x,y,h):return shapely.distance(shapely.points(x,y),Polygon(h))
def field(name,x,y):
 name=name.removesuffix("Flap")
 u=abs(y);sin=np.sin
 if name in tails:
  a,b,c,w=np.array(tails[name]).T
  v=(y-PchipInterpolator(a,b)(x))/PchipInterpolator(a,w)(x)
  return 3.7*v+.004*x+.51*sin(x*.023+2*v)+.21*sin(.043*x-v)+list(tails).index(name)*1.6
 if name.startswith('Wing'):
  # Fan the creases about the shoulder, following the three cloth-covered ribs.
  return 14*np.arctan2(x-186,u+12)+.27*sin(.033*x-.022*u)
 return .108*y-.024*x*np.sign(y)*np.tanh(u/32)+.46*sin(.021*x+.041*y)
def height(name,x,y):
 h=field(name,x,y)
 return 0.78*np.sin(h)+.21*np.sin(2.4*h+.016*x)+.045*np.sin(4.6*h-.031*x)+.009*np.sin(6*h+.012*x)
def paint(name,P,N):
 x,y,z=P.T;u=abs(y);up=N[:,2];sin=np.sin;g=x*0
 if name.startswith(('Spirit','WingLight','Eye')):
  if name=='Spirit':
   # A luminous base feeds unequal tongues which narrow and curl independently.
   light=.12+.46*ga((x-235)/51)*ga((u-26)/19)+.50*ga((x-486)/65)*ga((u-64)/15)
   light+=.23*ga((x-437)/48)*ga((y+4)/20)
   x=x+24
   for start,end,base,tip,amp,phase,width in [(510,310,-6,1,9,.4,8),(505,349,-12,-20,8,2,5),(495,326,4,17,8,4,5),(492,388,-7,14,6,1,4),(516,382,-17,-29,4,3,4)]:
    t=clamp((start-x)/(start-end));centre=base+(tip-base)*t+amp*sin(phase+9*t+1.4*sin(4*t))
    w=1.1+width*(1-t)**.74
    light+=.24*ga((y-centre)/w)*clamp((1-t)*5)*clamp((t+.12)*5)
    light+=.11*ga((y-centre+.35*w)/(.27*w+.6))*clamp((1-t)*6)*clamp((t+.12)*4)
  elif name.startswith('Eye'):light=.48+.56*ga((x-141)/29)
  else:light=.32+.48*ga((x-395)/22)+.10*sin(.25*u-.17*x)
  rgb=mix([7,118,46],[88,251,87],light*1.65);rgb=mix(rgb,[238,255,211],(light-.63)*2.15)
  glow=.15+.31*clamp(light)
  if name.startswith('WingLight'):
   # A narrow reverse opening in the lining, with dark cloth around it.
   d=dist(x,u,slit);a=np.where(up>.1,1,ga(d/4))
   rgb=mix([8,60,66],rgb,a);glow*=a
  return rgb,glow
 if name.startswith('Rail'):return mix([8,26,24],[73,94,60],clamp(.24+.42*up)**2),g
 flap=name.endswith("Flap");name=name.removesuffix("Flap");h=field(name,x,y)+1.1*flap;tail=name in tails;wing=name.startswith('Wing')
 folds=.5+.5*sin(h+.26*sin(2*h+.018*x))
 fibre=(.5+.5*sin(h*5.4+.023*x+.47*sin(h*2)))**4
 fine=(.5+.5*sin(3.2*h+.017*x))**4
 if tail:
  edge=shapely.distance(shapely.points(x,y),hems[name]);a=np.array(tails[name])[:,0];fade=clamp((x-a[0])/(a[-1]-a[0]))
 elif wing:
  edge=shapely.distance(shapely.points(x,u),Polygon(globals()['wing'],[slit]).boundary);fade=u/470
 else:
  edge=shapely.distance(shapely.points(x,y),Polygon(border,cuts).boundary);fade=x*0
 t=.07+.35*folds+.14*fine+.18*fibre+.055*up+.13*fade+.05*sin(.025*x+.036*y)
 if tail:
  # Light catches the broad drape and the frayed cloth near each broken end.
  t+=.24*fade+.10+.045*sin(x*.032+2*h)+.09*flap-.20*folds+.03*sin(.14*y+.027*x)
  t+=.10*sin(.021*x+.058*y)+.075*ga((fade-.84)/.14)
  t-=.09*fibre+.07*fine
 if name.startswith('Fold'):t+=.13
 if name=='Keel':t+=.19*ga((u-18-.03*x)/9)
 if wing:
  for m,c,end in rays:
   v=x-m*u-c;t+=(.36*ga(v/6)-.29*ga((v-12)/9))*clamp((end+30-u)/45)
 wear=ga(edge/4)*(.23+.33*folds+.14*fibre)
 if name!='Keel':t+=wear
 rgb=mix([1,21,31],[13,105,105],t)
 rgb=mix(rgb,[95,224,189],clamp((t-.535)*1.85)**1.45)
 # All visible fabrics sample the same openings in aircraft space.
 d=np.minimum.reduce([dist(x,y,main),dist(x,u,fore),dist(x,u,side),dist(x,u,eye),dist(x,u,slit)])
 d=np.hypot(d,np.maximum(0,8-z)*.84)
 spill=(.20*ga(d/12)+.14*ga(d/32))*(.76+.24*folds)
 if wing:
  # Light reaches the lower cut walls and fades at the rolled edge.
  spill+=.48*ga(dist(x,u,slit)/2)*clamp((12-z)/17)
 rgb=mix(rgb,[53,226,100],spill)
 if tail:rgb+=((.5+.5*sin(9*h+.11*x+sin(.037*y)))**5*ga((edge-7)/16)*23)[:,None]*[.3,1,.82]
 return rgb,.53*spill+.013
def bake(out):
 v=np.array(V,dtype='f');f=np.array(F,dtype=np.uint32);assert len(f)<=6000
 atlas=xatlas.Atlas();atlas.add_mesh(v,f);opt=xatlas.PackOptions();opt.resolution=1024;opt.padding=5;opt.bilinear=True
 atlas.generate(pack_options=opt);vm,idx,uv=atlas[0]
 assert np.array_equal(vm[idx],f)
 n=1024;tex=np.zeros((n,n,4));mask=np.zeros((n,n),bool);normalmap=np.full((n,n,3),[128,128,255],np.uint8)
 for name in dict.fromkeys(tags):
  chunks=[]
  for j in np.where(np.array(tags)==name)[0]:
   a=uv[idx[j]]*[n,-n]+[-.5,n-.5];p=v[f[j]]
   lo=np.ceil(a.min(0)).astype(int);hi=np.floor(a.max(0)).astype(int)
   Y,U=np.mgrid[lo[1]:hi[1]+1,lo[0]:hi[0]+1];xy=np.c_[U.ravel(),Y.ravel()]
   b=(xy-a[0])@np.linalg.inv(a[1:]-a[0]);b=np.c_[1-b.sum(1),b];ok=b.min(1)>=-1e-6
   normal=np.cross(p[1]-p[0],p[2]-p[0]);normal/=np.linalg.norm(normal)
   pos=b[ok]@p
   tangent=np.linalg.solve(uv[idx[j,1:]]-uv[idx[j,0]],p[1:]-p[0])
   T=tangent[0]/np.linalg.norm(tangent[0]);B=np.cross(normal,T);B*=np.sign(B@tangent[1])
   chunks.append(np.c_[xy[ok],pos,np.broadcast_to(np.r_[normal,T,B],(ok.sum(),9))])
  a=np.vstack(chunks);xx,yy=a[:,:2].astype(int).T
  rgb,g=paint(name,a[:,2:5],a[:,5:8]);tex[yy,xx]=np.c_[rgb,g*255];mask[yy,xx]=True
  if not name.startswith(('Spirit','Eye','Rail','WingLight')):
   x,y=a[:,2:4].T
   dx=(height(name,x+.4,y)-height(name,x-.4,y))/.8;dy=(height(name,x,y+.4)-height(name,x,y-.4))/.8
   grad=np.c_[dx,dy,np.zeros_like(dx)]
   nm=np.c_[-(grad*a[:,8:11]).sum(1),-(grad*a[:,11:14]).sum(1),np.ones_like(dx)]
   nm/=np.linalg.norm(nm,axis=1)[:,None];normalmap[yy,xx]=np.rint(127.5*(nm+1)).astype(np.uint8)
 nearest=distance_transform_edt(~mask,return_distances=False,return_indices=True)
 tex=tex[tuple(nearest)].clip(0,255).astype('uint8')
 for key,data in [('color',tex[:,:,:3]),('glow',tex[:,:,3]),('rough',np.full((n,n),162,np.uint8)),('metal',np.zeros((n,n),np.uint8)),('normal',normalmap[tuple(nearest)])]:
  Image.fromarray(data).save(out/('skin-'+key+'.png'))
 np.savez_compressed(out/'mesh.npz',V=v,T=f,uv=uv[idx],tags=tags)
 print(out,len(f),mask.mean())
if __name__=='__main__':
 build();bake(D)
 old=json.loads((D.parent/'r01/spec.json').read_text())
 (D/'spec.json').write_text(json.dumps(dict(parts=parts,bones=bones,mounts=old['mounts'],floaters=old['floaters']),indent=1))
