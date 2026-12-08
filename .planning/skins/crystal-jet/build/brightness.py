"""Measure the raw rear pictures before display resizing or preview bloom."""
from pathlib import Path
import numpy as np
from PIL import Image
B=Path(__file__).resolve().parent
sources=[B.parent/'edge/d/rear-rules.png',B/'r07/concept-rear.png',B/'r08/concept-rear.png']
def measure(path):
 rgb=np.asarray(Image.open(path).convert('RGB'),float)
 sky=np.median(rgb[:24],axis=(0,1))
 pixels=rgb[np.linalg.norm(rgb-sky,axis=2)>46]
 y=pixels@[.2126,.7152,.0722]
 return np.array([y.mean(),*np.percentile(y,[10,90]),100*np.mean(y<30)])
if __name__=='__main__':
 for f in sources:print(f.parent.name,measure(f).round(2))
