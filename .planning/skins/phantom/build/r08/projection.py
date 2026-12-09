import numpy as np,json
from pathlib import Path
D=Path(__file__).resolve().parent
M=np.array(json.loads((D/'camera.json').read_text()))
def project(x,y,z):
 a,b,_,w=M@np.array([x/1040,y/1040,z/1040,1])
 return np.array([320+311*a/w,284-233.25*b/w])
if __name__=='__main__':
 for x in [0,85,108,120,131,142,154,170,190]:
  print(x,*[project(x,x*y,x*z).round(1) for y,z in [(0,.19),(-.21,.085),(-.245,.01),(.21,.085),(.245,.01)]])
