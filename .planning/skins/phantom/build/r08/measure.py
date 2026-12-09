from pathlib import Path
import numpy as np,json
from PIL import Image
D=Path(__file__).resolve().parent
Image.open(D.parents[1]/'eyes-reference.png').convert('L').point(lambda x:255*max(0,min(1,(x-11)/113))).save(D/'contrast.png')
m=np.load(D.parent/'r04/mesh.npz')
tri=m['V'][m['T'][np.isin(m['tags'],['Shroud','Keel'])]]
def cut(s):
 x=226*s
 pts=[]
 for i in range(3):
  a,b=tri[:,i],tri[:,(i+1)%3]
  sel=(np.minimum(a[:,0],b[:,0])<=x)&(np.maximum(a[:,0],b[:,0])>=x)&(a[:,0]!=b[:,0])
  p,q=a[sel],b[sel];pts.extend(p+(q-p)*((x-p[:,0])/(q[:,0]-p[:,0]))[:,None])
 p=np.array(pts);return [float(abs(p[:,1]).max()),float(p[:,2].max()),float(-p[:,2].min())]
data={str(s):cut(s) for s in [.15,.35,.48,.58,.68,.8,1.]}
print(data);(D/'outline.json').write_text(json.dumps(data,indent=2))
