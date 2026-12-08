"""Fit the approved picture using Pirate's perspective projection and known corners."""
from make_spec import *
from scipy.optimize import least_squares
from scipy.spatial.transform import Rotation
marks=[((0,0,6),(184,821)),((242,0,70),(731,391)),((358,0,70),(981,250)),
 ((249,-39,48),(868,445)),((297,-68,49),(1045,411)),((297,68,49),(664,295)),
 ((357,-199,48),(1549,455)),((357,199,48),(440,108)),
 ((416,-24,70),(1144,209)),((416,24,70),(1019,159)),((480,-24,54),(1255,191)),((480,24,54),(1139,142))]
X=np.array([p for p,q in marks])/480;Y=np.array([q for p,q in marks])
def camera(p):
 a,b,roll,dist,f,dx,dy=p
 R=Rotation.from_euler('ZXY',[a,b,roll]).as_matrix()
 C=np.array([.5,0,.06])+R@np.array([dx,dy,dist])
 return R,C,f
def err(p):
 R,C,f=camera(p);x,y,z=((X-C)@R).T
 return (np.c_[836-f*x/z,470.5+f*y/z]-Y).ravel()
fit=least_squares(err,[-.9,1.1,0,3,4500,0,0],bounds=([-1.4,.6,-.15,1.4,1200,-.25,-.25],[-.3,1.5,.15,12,25000,.25,.25]),x_scale='jac')
R,C,f=camera(fit.x)
(B/'camera.json').write_text(json.dumps(dict(rotation=R.tolist(),at=C.tolist(),f=f,errors=err(fit.x).reshape(-1,2).round(1).tolist()),indent=1)+'\n')
print(fit.x,err(fit.x).round(1))

