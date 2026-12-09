"""Fixed sample patches on the shared camera frame. No exposure adjustment."""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np,json
D=Path(__file__).resolve().parent
regions={'under eye':[(402,281),(449,266),(484,242),(466,264),(423,290)],
 'channel':[(312,355),(377,314),(483,253),(480,263),(380,321),(312,360)],
 'outer crease':[(530,207),(550,187),(562,163),(547,199),(534,216)],
 'roof':[(365,147),(411,92),(485,105),(401,184)]}
result={}
for name,file in [('study','../r08/reference-angle.png'),('round9','../r09/nose.png'),('round10','../r10/nose.png'),('round11','nose.png')]:
 im=Image.open(D/file).convert('L');assert im.size==(1280,960)
 result[name]={}
 for key,points in regions.items():
  mask=Image.new('1',im.size);ImageDraw.Draw(mask).polygon([(round(x*16/9),round(y*16/9)) for x,y in points],fill=1)
  a=np.asarray(im)[np.asarray(mask)]
  result[name][key]=np.percentile(a,[10,50,90]).round(1).tolist()
print(result)
(D/'shadows.json').write_text(json.dumps(result,indent=2))
