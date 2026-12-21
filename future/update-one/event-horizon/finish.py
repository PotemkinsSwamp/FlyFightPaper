"""Material fields in wing coordinates. All lighting in the deck print follows the folds."""
import cv2
import numpy as np

def bell(x,width):
    return np.exp(-(x/width)**2)

def tint(value,bgr):
    return value[...,None]*np.asarray(bgr)

def mix(a,b,t):
    return a+(b-a)*np.clip(t[...,None],0,1)

def grain(x,y,seed,stretch=1):
    rng=np.random.default_rng(seed)
    cloud=np.zeros_like(x)
    for size,weight in [(1.2,.74),(.48,.44),(.23,.27),(.1,.16),(.045,.09)]:
        values=rng.standard_normal((88,123)).astype('f')
        cloud+=weight*cv2.remap(values,(x/size/stretch).astype('f'),(y/size).astype('f'),
                           cv2.INTER_CUBIC,borderMode=cv2.BORDER_WRAP)
    return cloud

def curve(s,values):
    # Cubic Hermite with flat tangents at local extrema.
    knots,y=np.transpose(values)
    m=np.gradient(y,knots)
    m[1:-1][np.diff(y)[1:]*np.diff(y)[:-1]<=0]=0
    i=np.clip(np.searchsorted(knots,s)-1,0,len(knots)-2)
    w=knots[i+1]-knots[i]
    t=np.clip((s-knots[i])/w,0,1)
    return y[i]+(y[i+1]-y[i])*t*t*(3-2*t)+t*(1-t)*w*((1-t)*m[i]-t*m[i+1])

def stars(im,seed,count):
    rng=np.random.default_rng(seed)
    h,w=im.shape[:2]
    y,x=np.mgrid[-17:18,-17:18]
    r=np.hypot(x,y)
    for i in range(count):
        j,k=rng.integers(18,h-18),rng.integers(18,w-18)
        size=rng.uniform(.43,1.12) if i%12 else 1.74
        c=[246,86,63] if i%3 else [255,43,180]
        flare=bell(x,.48*size)*bell(y,3*size)+bell(y,.45*size)*bell(x,4.6*size)
        star=tint(.32*bell(r,size*4)+.35*flare,c)+tint(bell(r,size),[255,242,217])
        im[j-17:j+18,k-17:k+18]+=star

def deck(z,x):
    # Blue-black enamel, with strands of ionised violet gas curling inwards.
    r=np.hypot(z-10.43,x)
    v=x-.23*np.sin(.92*z)-.25*np.sin(.86*r)-.29*z
    warp=grain(z,v,4,2.3)
    dust=grain(z,v+.24*warp,31,2.1)
    gas=grain(z,v+.11*dust,23,1.7)
    sky=[28,6,13]+tint(np.clip(.55+.27*warp+.35*dust,0,1)**2,[96,15,35])
    sky+=tint(bell(gas-.2,.37)*(.78+.4*warp),[51,7,32])
    sky+=tint(bell(gas-.21,.104)*(.77+.48*dust),[51,18,40])
    sky+=tint(bell(r-2.66-.20*dust,.27),[49,7,28])
    sky+=tint(bell(x-2.25-.8*(z-10)-.13*warp,.33),[55,3,41])
    stars(sky,35,490)
    # One smooth S of nacre. Dark pinstripe and bright edges sit on opposite
    # sides of the iridescent centre. The rear stroke follows the wing return.
    path=curve(z,[(2,.56),(5,1.06),(7.9,1.61),(9.6,1.46),(10.95,1.14),
                  (12,1.34),(13.22,2.14),(13.75,3.68),(16,5.4)])
    half=curve(z,[(2,.04),(5,.21),(8,.47),(9.55,.42),(11.2,.17),(12.32,.32),
                  (13.22,.35),(13.65,.075),(16,.01)])
    cross=(x-path)/half
    d=np.abs(x-path)-half
    flame=grain(z,cross*.31,99,2.15)
    nacre=np.array([192,119,159])+tint(np.sin(z*1.4+1.93*flame),[17,22,-34])
    nacre+=tint(bell(cross+.29+.12*flame,.37),[49,72,73])
    nacre+=tint(bell(cross-.46-.11*flame,.16),[42,52,13])
    nacre+=tint(bell(flame-.23,.13),[15,24,14])
    nacre+=tint(bell(d,.021),[102,139,160])
    sky+=tint(bell(d,.14),[77,9,98])
    sky=mix(sky,nacre,.5-d*54)
    sky+=tint(bell(d-.017,.019),[133,84,160])
    sky+=tint(bell(d-.115,.013),[75,26,50])
    # The same violet and cyan rim travels all the way to the blade tip.
    edge=.6138*(z-3.25)+.8-x
    tail=13.54+.1096*(x-2.01)-z
    # Fade the straight perimeter where it turns into the curved rear fillet.
    dist=np.minimum(np.abs(edge)*.85,np.abs(tail)+np.maximum(0,2.25-x)*.86)
    hue=(1+np.sin(z*1.65+x*.72))*.5
    sky+=tint(bell(dist,.16),[120,22,16])+tint(bell(dist,.10)*hue,[0,56,17])
    sky+=tint(bell(dist,.034),[188,102,91])
    sky+=tint(bell(x-1.01,.095),[43,8,40])
    sky=mix(sky,np.array([47,8,41]),np.clip((4.32-z)/1.2,0,1)*.80)
    return np.clip(sky,0,255)

def pearl(u,v):
    # Across the feather, from the feathered base to the sharp inner point.
    wave=grain(3*v,u,15,2.25)
    p=grain(v*6,u*3+.12*wave,5,2.9)
    a=u+.025*p+.033*np.sin(7*v)
    col=np.array([132,43,85])+tint(bell(a-.53,.36),[84,94,82])
    col+=tint(np.sin(1.3*p+2.1*wave+7*v),[7,27,-33])
    col+=tint(bell(a-.34-.025*wave,.12),[53,68,81])
    col+=tint(bell(a-.62-.035*wave,.042),[42,60,42])
    col+=tint(bell(wave+.18,.09),[13,18,14])
    col+=tint(bell(u-.13,.028)+bell(u-.9,.022),[195,170,177])
    col+=tint(bell(u-.86,.051),[78,4,118])
    fade=np.minimum(np.minimum(u,1-u)*10,v*4.2)
    return np.clip(mix(np.array([65,12,36]),col,fade),0,255)

def spine(x,v):
    # Compressed whirlpool at the seat, with flecks pulled along the fold.
    s=x*16.83/603
    r=np.hypot((s-10.43)*.77,v)
    wave=grain(s,2*v,30,2.85)
    curve=.67+.12*np.sin(2*s+wave*.42)
    dust=bell(v-curve,.17)*(.6+.4*wave)
    swirl=bell(r-1.13,.29)*(.5+.5*np.cos(32*r+v*3.6))
    fleck=bell(wave-.75,.09)*bell(v-.58,.33)
    return tint(dust,[67,8,22])+tint(swirl,[112,22,61])+tint(fleck,[46,12,23])

def trim(tex):
    # Unused nose corner of the atlas, clear of both the wing and keel.
    v,u=np.mgrid[0:204,0:288]
    tex[214:418,8:296]=pearl((u-3)/281,(v-3)/197)
    y,x=np.mgrid[0:196,0:200]
    h=y/195
    u=x/199
    drift=grain(u*3,h*2,19,1.7)
    root=h-.19*u
    fin=[51,7,27]+tint(np.clip(drift*.48+.5,0,1),[63,25,47])
    fin+=tint(bell(root-.026,.106),[96,47,118])
    fin+=tint(bell(root-.017,.015),[125,165,210])
    fin+=tint(bell(root-.15,.012),[98,56,22])
    fin+=tint(bell(h-.99,.04)+bell(u-.03,.025),[110,66,129])
    stars(fin,23,28)
    tex[:196,816:1016]=np.clip(fin,0,255)
