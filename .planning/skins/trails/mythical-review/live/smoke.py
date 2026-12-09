"""Periodic, domain-warped density field for the Spirit Wake 3D smoke material."""
import numpy as np

def material(veil=False):
    rng=np.random.default_rng(735)
    v,u=np.mgrid[0:1024,0:256]
    x=u/256
    y=v/1024

    def noise(x,y,n,m):
        grid=rng.uniform(-1,1,(m,n))
        a,b=x*n,y*m
        i,j=np.floor(a).astype(int),np.floor(b).astype(int)
        a-=i
        b-=j
        a=a*a*(3-2*a)
        b=b*b*(3-2*b)
        return ((1-b)*((1-a)*grid[j%m,i%n]+a*grid[j%m,(i+1)%n])+
                b*((1-a)*grid[(j+1)%m,i%n]+a*grid[(j+1)%m,(i+1)%n]))

    def field(x,y):
        return sum(.54**k*noise(x,y,3*2**k,7*2**k) for k in range(6))
    tau=2*np.pi
    # Both axes tile. One wraps the circumference, the other flows aft.
    a=field(x,y)
    b=field(x+.13*a,y+.025*a)
    z=x+.10*np.sin(tau*(2*y+x))+.08*a+.05*b
    grain=field(2*z,y+.02*b)
    streak=.5+.5*np.sin(tau*(5*z+y)+1.8*grain)
    density=np.clip(.45+.41*b+.30*grain+.20*streak,0,1)
    # The most common bright colour inside the round 11 Spirit is 58,250,45.
    stops=[0,.25,.48,.66,.80,.93,1]
    colors=np.array([[4,40,42],[5,72,56],[15,152,56],[58,250,45],
                     [52,242,51],[77,251,68],[134,255,103]])
    if veil:
        # Only the outer vapour carries the dark emerald of the shroud.
        colors=np.array([[3,24,28],[4,41,42],[5,58,51],[6,78,59],
                         [10,99,71],[22,134,91],[53,174,114]])
    rgb=np.stack([np.interp(density,stops,c) for c in colors.T],axis=2)
    alpha=np.clip((density-.40)*1.75,0,1)**1.65
    if veil:
        alpha=np.clip((density-.18)*1.55,0,1)**1.25
    return np.dstack((rgb,255*alpha)).astype('uint8').tobytes()
