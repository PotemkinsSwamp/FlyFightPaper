"""Exact stepped solids. Run python -B make_spec.py r01 hull|stripe|wings|tail|lights|whole.
Uses the Pirate map and mesh interchange format. No changes to the shared loft builder.
"""
from pathlib import Path
import sys,json,itertools
import numpy as np
from PIL import Image
B=Path(__file__).resolve().parent
M=B.parent/'measure'
ROOT=B.parents[3]
sys.path[:0]=[str(M),str(ROOT/'.claude/skills/concept-to-blender')]
from structure import nose,rails,wing
import sheet_tools
mp=json.loads((M/'piece-map.json').read_text())
palette=dict(riser=(0,153,179),navy=(32,48,112),cyan=(4,252,254),lime=(196,252,29),pink=(244,2,195),tip=(253,3,229),white=(255,235,250),dark=(32,21,69))
groups={'hull':[1,2],'stripe':[1,2,*range(3,11)],'wings':[1,11,12,13],'tail':[1,14,15,16,17],'lights':[1,11,14,*range(18,25)],'whole':list(range(1,25))}
from upper_shape import pieces
def surface(boxes):
 # Keep identical subdivisions on both sides of every edge. Only exterior cells survive.
 axes=[sorted({v for b in boxes for v in b[2*j:2*j+2]}) for j in range(3)]
 cells=set()
 for b in boxes:
  cells.update(itertools.product(*(range(a.index(b[2*j]),a.index(b[2*j+1])) for j,a in enumerate(axes))))
 def shift(c,j,d):return tuple(x+(d if k==j else 0) for k,x in enumerate(c))
 for c in sorted(cells):
  for j,d in itertools.product(range(3),[-1,1]):
   if shift(c,j,d) in cells:continue
   u,v=(j+1)%3,(j+2)%3
   if d<0:u,v=v,u
   q=shift(c,j,int(d>0))
   corners=[q,shift(q,u,1),shift(shift(q,u,1),v,1),shift(q,v,1)]
   rim=[]
   for axis,sign in [(u,-1),(u,1),(v,-1),(v,1)]:
    t=shift(c,axis,sign);rim.append(t not in cells or shift(t,j,d) in cells)
   yield [[axes[k][p[k]] for k in range(3)] for p in corners],j,d,tuple(rim)
def build(rd,parts,gun=False):
 rd.mkdir(parents=True,exist_ok=True)
 V=[];T=[];P=[];UV=[];keys={};names=[];ids=[]
 for pi,(i,c,boxes) in enumerate(parts):
  lookup={};names.append('part_%02d_%02d'%(i,pi));ids.append(i)
  for pts,j,d,rim in surface(boxes):
   col=c
   if i==1 and j==2 and d<0 and pts[0][2]==10.5:col='lime' if pts[0][1]<0 else 'tip'
   if i in (15,16,17) and j!=2:col='riser' if j==0 and d>0 else 'navy'
   if i==11 and not gun and (j!=2 or d<0):
    col='pink' if j==0 and pts[0][0]==249 and abs(np.mean(pts,axis=0)[1])<61 else 'navy'
   key=(col,rim);slot=keys.setdefault(key,len(keys))
   assert slot<100
   idx=[]
   for p in pts:
    if tuple(p) not in lookup:lookup[tuple(p)]=len(V);V.append(p)
    idx.append(lookup[tuple(p)])
   for tri in [(0,1,2),(0,2,3)]:
    T.append([idx[t] for t in tri]);P.append(pi)
    UV.append([[(slot%10*102+9+83*(t in (1,2))+.5)/1024,1-(slot//10*102+9+83*(t>=2)+.5)/1024] for t in tri])
 atlas=np.zeros((1024,1024,3),np.uint8);glow=np.zeros((1024,1024),np.uint8)
 y,x=np.mgrid[:102,:102];x=np.clip(x-9,0,83);y=np.clip(y-9,0,83)
 for (col,rim),slot in keys.items():
  dist=np.minimum.reduce([a if edge else np.full_like(x,100) for a,edge in zip([x,83-x,y,83-y],rim)])
  shade=1-.075*np.exp(-dist/5)+.045*np.exp(-((dist-2)/1.7)**2)
  sl=np.s_[slot//10*102:slot//10*102+102,slot%10*102:slot%10*102+102]
  atlas[sl]=np.clip(shade[:,:,None]*palette[col],0,255)
  glow[sl]=dict(cyan=105,lime=92,pink=60,tip=108,white=255).get(col,0)
 Image.fromarray(atlas).save(rd/'skin-color.png');Image.fromarray(glow).convert('RGB').save(rd/'skin-glow.png')
 Image.new('RGB',(1024,1024),(128,128,255)).save(rd/'skin-normal.png')
 np.savez(rd/'mesh.npz',V=(np.array(V)/480).astype(np.float32),T=T,part=P,map=ids,names=names,uv=UV)
 spec=dict(parts=[dict(name=n,map=i,mirror=False) for n,i in zip(names,ids)],only=sorted(set(ids)),mounts=[] if gun else [[266,-69,16],[266,69,16],[311,-133,16],[311,133,16]] if len(parts)==32 else [])
 (rd/'spec.json').write_text(json.dumps(spec,indent=1)+'\n')
 print(rd,len(T),'triangles',len(ids),'solids')
if __name__=='__main__':
 r,g=sys.argv[1:3];rd=B/r if g=='whole' else B/r/g
 parts=pieces(groups[g]);build(rd,parts)
