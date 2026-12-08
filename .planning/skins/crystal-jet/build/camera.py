"""Match the common landmarks. The approved wider spike tips are held out."""
from shape import *
def hero_fit():
 xyz=np.array([[0,0,0],[433,SPAN/2,1],[433,-SPAN/2,1],[485,0,3],[205,-16,27],[205,-49,1],[230,0,46]],float)/L
 target=np.array([hero[0],hero[1],hero[2],hero[5],[633,458],[679,517],[710,302]])
 def camera(p):
  a,b,c,dist,f,dx,dy=p
  R=Rotation.from_euler('ZXY',[a,b,c]).as_matrix()
  return R,np.array([.5,0,.02])+R@[dx,dy,dist],f
 def project(p,v):
  R,C,f=camera(p);x,y,z=((v-C)@R).T
  return np.c_[836-f*x/z,470.5+f*y/z]
 def error(p):
  return ((project(p,xyz)-target)*np.array([1.6,1,1,1.8,1,.8,.65])[:,None]).ravel()
 p=least_squares(error,[-.9,1.12,0,6,11000,0,0],bounds=([-1.6,.4,-.4,1.3,500,-1,-1],[-.1,1.55,.4,45,110000,1,1]),x_scale='jac').x
 R,C,f=camera(p);q=project(p,V/L)
 print('Projected bounds',q.min(0),q.max(0))
 return dict(rotation=R.tolist(),at=C.tolist(),f=f,landmarks=target.tolist(),projected=project(p,xyz).round(1).tolist())
if __name__=='__main__':print(hero_fit())
