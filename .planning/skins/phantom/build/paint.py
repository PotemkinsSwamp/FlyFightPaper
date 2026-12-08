"""Bake continuous cloth folds, crevice shade and green light in aircraft coordinates."""
from shape import *
import xatlas,cv2,shapely
from PIL import Image
from scipy.ndimage import distance_transform_edt
def clamp(x):return np.clip(x,0,1)
def mix(a,b,t):return np.asarray(a)+(np.asarray(b)-a)*clamp(t)[:,None]
def ga(x):return np.exp(-x*x)
def dist(x,y,h):return shapely.distance(shapely.points(x,y),Polygon(h))
def paint(name,P,N):
 x,y,z=P.T;u=abs(y);up=N[:,2];sin=np.sin;g=x*0
 if name.startswith(('Spirit','WingLight','Eye','Wisp')):
  v=y if name=='Spirit' else u
  if name=='Spirit':
   f=sin(x*.060)*5+sin(x*.031)*4
   q=v-f;hot=ga(q/19)*ga((x-495)/91)
   ribbons=ga(q/4)+.65*ga((q+11+3*sin(x*.038))/3)+.54*ga((q-13-3*sin(x*.045))/3)
   light=.12+.08*sin(q*.18+x*.023+sin(x*.086))+.25*hot+.52*ribbons+.08*ga((x-485)/58)
   light+=.46*ga((x-248)/62)+.32*ga((u-65)/13)*ga((x-492)/58)
  elif name.startswith('Eye'):light=.45+.64*ga((x-134)/29)
  elif name=='Wisp':light=.20+.61*ga((x-16)/10)
  else:light=.35+.5*ga((x-399)/20)+.14*sin(y*.32+x*.16)
  rgb=mix([5,119,48],[78,250,82],light*1.6);rgb=mix(rgb,[223,255,208],(light-.62)*2)
  return rgb,.24+.38*clamp(light)
 if name.startswith(('Rail','Spar')):
  t=clamp(.21+.43*up+.12*sin(.042*x)+.12*sin(.08*y))
  return mix([5,20,24],[113,137,81],t**2),g
 wing=name.startswith('Wing');tail=name in tails
 if tail:
  a,b,c,w=np.array(tails[name]).T;v=(y-np.interp(x,a,b))/np.maximum(4,np.interp(x,a,w))
  phase=5*v+.015*x+1.2*sin(.016*x+v);edge=abs(v);fade=clamp((x-a[0])/(a[-1]-a[0]))
 elif wing:
  phase=(x-.54*u)*.081+1.4*sin(.022*u+.023*x)+.7*sin(.04*u);edge=clamp((x-.56*u-309)/81);fade=u/460
 else:
  phase=.114*u-.024*x+1.2*sin(.026*x+.033*u)+.6*sin(.061*u-.009*x)
  edge=clamp(u/np.interp(x,X,W));fade=x/820
 folds=.5+.5*sin(phase+.47*sin(phase*1.9+.029*x))
 fine=.5+.5*sin(phase*3.1+.062*x+1.7*sin(.08*x+phase))
 weave=sin(.65*x+.37*y)*sin(.23*y-.48*x)
 t=.11+.42*folds+.17*fine**3+.14*edge**3+.09*up+.035*weave+.06*sin(x*.028+y*.012)
 if tail:t+=.34*fade+.21*edge+.14*sin(phase*2+.06*x)*edge
 if name.startswith('Shoulder'):t+=.12
 if name.startswith("Fold"):t+=.18
 if name=='Keel':t+=.16*ga((u-18-.03*x)/9)+.12*ga(y/7)
 rgb=mix([1,19,29],[12,96,98],t)
 rgb=mix(rgb,[53,184,162],clamp((t-.61)*1.85)**1.6)
 if not tail:rgb*=1-.23*ga((u-79)/11)[:,None]
 if wing:
  d=dist(x,u,slit)
  for slope,offset in [(.54,242),(.94,209),(1.65,166)]:
   rgb*=1-.32*ga((x-slope*u-offset-4)/7)[:,None]
 elif tail:
  d=np.hypot((x-545)*.63,y+9)+12
 else:
  d=np.minimum.reduce([dist(x,y,main),dist(x,u,fore),dist(x,u,side),dist(x,u,eye)])
  if name=='Keel':d=d+24+abs(z)*.65
 spill=(.33*ga(d/12)+.16*ga(d/37))*(.77+.23*folds)
 if name=='Lap':spill+=.19*ga((x-552)/42)
 rgb=mix(rgb,[40,214,93],spill)
 rgb+=((.5+.5*sin(phase*6+.075*x+sin(y*.22)))**7*folds*24)[:,None]*[.24,1,.85]
 return rgb,.51*spill+.014
def bake(out):
 v=np.array(V,dtype='f');f=np.array(F,dtype=np.uint32);assert len(f)<4000
 atlas=xatlas.Atlas();atlas.add_mesh(v,f);opt=xatlas.PackOptions();opt.resolution=1024;opt.padding=5;opt.bilinear=True
 atlas.generate(pack_options=opt);vm,idx,uv=atlas[0]
 assert np.array_equal(vm[idx],f)
 n=1024;tex=np.zeros((n,n,4));mask=np.zeros((n,n),bool)
 for name in dict.fromkeys(tags):
  chunks=[]
  for j in np.where(np.array(tags)==name)[0]:
   a=uv[idx[j]]*[n,-n]+[-.5,n-.5];p=v[f[j]]
   lo=np.ceil(a.min(0)).astype(int);hi=np.floor(a.max(0)).astype(int)
   Y,U=np.mgrid[lo[1]:hi[1]+1,lo[0]:hi[0]+1];xy=np.c_[U.ravel(),Y.ravel()]
   b=(xy-a[0])@np.linalg.inv(a[1:]-a[0]);b=np.c_[1-b.sum(1),b];ok=b.min(1)>=-1e-6
   normal=np.cross(p[1]-p[0],p[2]-p[0]);normal/=np.linalg.norm(normal)
   chunks.append(np.c_[xy[ok],b[ok]@p,np.broadcast_to(normal,(ok.sum(),3))])
  a=np.vstack(chunks);xx,yy=a[:,:2].astype(int).T
  rgb,g=paint(name,a[:,2:5],a[:,5:]);tex[yy,xx]=np.c_[rgb,g*255];mask[yy,xx]=True
 nearest=distance_transform_edt(~mask,return_distances=False,return_indices=True)
 tex=tex[tuple(nearest)].clip(0,255).astype('uint8')
 for key,data in [('color',tex[:,:,:3]),('glow',tex[:,:,3]),('rough',np.full((n,n),162,np.uint8)),('metal',np.zeros((n,n),np.uint8)),('normal',np.broadcast_to(np.uint8([128,128,255]),(n,n,3)))]:
  Image.fromarray(data).save(out/('skin-'+key+'.png'))
 np.savez_compressed(out/'mesh.npz',V=v,T=f,uv=uv[idx],tags=tags)
 print(out,len(f),mask.mean())
if __name__=='__main__':
 build();bake(D)
 mounts=[[373,s*87,wingbase(373,87)-2] for s in [-1,1]]+[[414,s*188,wingbase(414,188)-2] for s in [-1,1]]
 floats=[[565,-408,8],[577,411,13],[864,-219,1],[872,175,6]]
 (D/'spec.json').write_text(json.dumps(dict(parts=parts,bones=bones,mounts=mounts,floaters=floats),indent=1))
 V.clear();F.clear();tags.clear();parts.clear()
 tube('Wisp',[(0,0,0,.4,.4),(8,-3,2,5,4),(17,-2,3,8,6),(25,2,5,6,5),(33,4,7,4,3),(44,-1,1,2,2),(53,-3,-6,.25,.25)])
 tube('Wisp',[(12,-2,3,2,2),(23,-4,6,3,2),(32,-6,8,1.5,1),(40,-4,10,.2,.2)],6)
 out=D.parents[1]/'floaters';out.mkdir(exist_ok=True);bake(out)
