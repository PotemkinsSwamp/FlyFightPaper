import numpy as np,cv2,json
from pathlib import Path
D=Path(__file__).resolve().parent
def load(n):
 d=np.load(D/(n+'.npz'));return d['v'],d['t']
def mask(v,t,a,b):
 p=np.rint((v[:,[a,b]]*[1,-1]+[.04 if a==0 else .54,.44 if b==1 else .13])*2000).astype('i')
 im=np.zeros((1760 if b==1 else 520,2160),'uint8')
 for f in p[t]:cv2.fillConvexPoly(im,f,1)
 return im
if __name__=='__main__':
 rows=[];scores={}
 for name,a,b in [('top',0,1),('side',0,2),('rear',1,2)]:
  v,t=load('source');w,f=load('low')
  mid=lambda p:(p.min(0)+p.max(0))/2
  w=(w-mid(w))*np.ptp(v[:,0])/np.ptp(w[:,0])+mid(v)
  x,y=mask(v,t,a,b),mask(w,f,a,b)
  scores[name]=round(float((x&y).sum()/(x|y).sum()),5)
  rows.append(np.array([[24,23,19],[70,90,245],[240,170,30],[175,195,180]],np.uint8)[x+2*y])
 print(scores);(D/'scores.json').write_text(json.dumps(scores));cv2.imwrite(str(D/'outlines.png'),np.vstack(rows))
