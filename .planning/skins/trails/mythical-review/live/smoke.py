"""Periodic, domain-warped density field for the Spirit Wake ribbon material."""
import numpy as np

def material():
    rng=np.random.default_rng(735)
    v,u=np.mgrid[0:1024,0:256]
    x=u/255*2-1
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
    a=field(x*.42,y)
    b=field(x*.65+.19*a,y+.022*a)
    z=x+.14*np.sin(tau*y*2)+.11*np.sin(tau*y*4+3*x)+.19*a+.11*b
    grain=field(z*1.7,y+.033*b)
    flow=z+.064*grain
    edge=np.clip((1-np.abs(x))/.23,0,1)
    fog=np.exp(-2.8*flow**2)
    folds=.5+.5*np.sin(flow*29+3*b+1.7*grain)
    heart=np.exp(-12*(flow+.03*b)**2)
    vein=np.exp(-155*(flow+.16*np.sin(tau*y*3+.9*a))**2)
    tongue=np.exp(-110*(flow-.23*np.sin(tau*y*3+2*b))**2)
    power=np.clip(.09+.12*a+.13*grain+.21*folds+.34*heart+.21*tongue+.17*vein,0,1)
    stops=[0,.19,.39,.58,.76,.94,1]
    colors=np.array([[3,36,55],[4,76,88],[8,151,142],[22,218,135],
                     [99,255,127],[162,255,145],[226,255,190]])
    rgb=np.stack([np.interp(power,stops,c) for c in colors.T],axis=2)
    alpha=edge*np.clip(fog*(1.12+.26*grain+.17*folds)+.12*b,0,1)
    return np.dstack((rgb,255*alpha)).astype('uint8').tobytes()
