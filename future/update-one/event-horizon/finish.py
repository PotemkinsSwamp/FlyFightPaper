"""Shared Event Horizon finish. RGB in 0..255, coordinates in studs or patch space."""
import math
import cv2
import numpy as np


def band(x,width):
    return np.exp(-(x/width)**2)


def tint(weight,rgb):
    return weight[...,None]*np.array(rgb)


def blend(a,b,t):
    return a+(b-a)*np.clip(t[...,None],0,1)


def ramp(t,stops):
    k,v=zip(*stops)
    return np.stack([np.interp(t,k,c) for c in zip(*v)],axis=-1)


def wing(z,x,lower):
    # Cool blue steel. Wide reflections, a shadow in the valley next to
    # the keel and a few faint veins crossing the otherwise dark face.
    r=np.hypot(z-10.43,x)
    v=x-.56*z+.33*np.sin(.78*z)+.29*np.sin(r*1.6)
    base=ramp(x,[(0,(15,7,36)),(.9,(18,8,46)),(1.9,(34,17,81)),
                 (3.7,(20,16,54)),(5.3,(18,13,49)),(7.5,(30,21,83))])
    base+=tint(band(v+2.16,.64),[15,14,37])
    base+=tint(band(r-1.62,.62),[25,1,47])
    base+=tint(band(v+.6,.18),[8,12,23])
    flow=v+.06*np.sin(3*x+2*z)+.033*np.sin(6*z+5*v)+.014*np.sin(17*x-5*z)
    thread=np.cos(6.4*flow+np.sin(z*2+flow*3))
    base+=tint((.15+.85*band(v+2.4,1.6))*band(thread-.55,.23),[10,3,19])
    # The star count deliberately stays sparse. No large lens flares.
    for j,(s,a) in enumerate([(6.53,2.42),(10.1,4.56),(9.31,2.4),(11.54,3.06),
                             (12.27,4.4),(13.3,5.91),(12.41,2.03),(8,2.65),
                             (10.34,3.65),(13.39,6.68),(11.67,1.83),(13.5,4.93)]):
        dist=np.hypot(z-s,x-a)
        base+=tint(band(dist,.021+(j%3)*.003),[76,95,145])+tint(band(dist,.09),[5,12,34])
    lead=.8+.61379*(z-3.25)-x
    trailing=13.54+.1096*(x-2.01)-z
    edge=np.minimum(abs(lead),abs(trailing)+np.maximum(0,2.2-x))
    base+=tint(band(edge,.105),[9,10,39])
    if not lower:return base
    # Mirror the crescent cuts and the long curved pearl inlay under the wings.
    path=.68+2.15*band(z-9.6,2.69)
    w=.106+.48*band(z-9.2,2.96)
    q=(x-path)/w
    shell=ramp(q,[(-1,(83,51,163)),(-.77,(142,108,211)),(-.27,(193,176,239)),
                  (.02,(215,219,245)),(.5,(166,140,209)),(.99,(80,60,153))])
    base=blend(base,shell,(1-abs(q))*13)
    base+=tint(band(abs(x-path)-w,.026),[85,43,112])
    for j in range(3):
        t=(x-2.66-j*.08)/(2.43-j*.23)
        s=z-(10.81+j*.89+.36*t+.88*t*t)
        half=.246*np.clip(4*t*(1-t),0,1)
        dist=abs(s)-half
        base+=tint(np.clip(-dist*12,0,1),[61,24,106])
        base+=tint(band(s+half,.032)*np.clip(half*15,0,1),[119,95,140])
    return base


def nacre(u,t):
    # Low-amplitude shifts in hue under a single broad white reflection.
    wave=np.sin(t*9+u*5+.48*np.sin(17*t-6*u))
    sheen=u+.093*wave+.041*np.sin(18*t-3*u)
    col=ramp(sheen,[(0,(160,134,194)),(.17,(202,185,225)),
                    (.35,(227,220,247)),(.52,(194,195,231)),(.72,(196,164,221)),
                    (.94,(167,155,207)),(1,(123,100,175))])
    col+=tint(np.sin(t*8-3*u),[9,1,-6])+tint(wave,[-4,7,2])
    col+=tint(band(sheen-.35,.065),[19,23,14])
    return col


def crescent(u,t):
    # The actual cross sections run from the fillet to the top and then
    # back down. The dark return makes the bevel readable from behind.
    d=np.minimum(np.minimum(u,1-u),np.minimum(t,1-t))
    side=ramp(d,[(0,(25,12,57)),(.024,(52,26,99)),(.046,(87,59,129)),
                 (.061,(129,97,179)),(.083,(255,245,255)),(.104,(220,206,246))])
    field=nacre(u,.76*t)
    field+=tint(band(t-.15,.125),[20,8,14])
    field-=tint(band(t-.89,.15),[28,26,23])
    field+=tint(band(t+.28*u-.52,.091),[28,33,23])
    field+=tint(band(d-.116,.019),[27,36,26])
    return blend(side,field,(d-.084)/.045)


def shoulder(u,t):
    a=u+.051*np.sin(t*18)
    base=nacre(u,t*1.18)*.89
    base+=tint(band(a-.35,.23)*band(t-.42,.16),[44,42,32])
    base+=tint(band(a-.69,.075)*band(t-.65,.25),[25,23,38])
    base+=tint(np.sin(9*t+1.2*np.sin(13*a+t)),[12,4,0])
    base+=tint(band(a-.221,.044)+.7*band(t+.13*u-.47,.073),[38,39,27])
    rim=ramp(u,[(0,(73,26,138)),(.085,(162,90,201)),(.137,(243,204,252)),
                (.88,(192,150,235)),(.96,(111,54,186)),(1,(50,16,124))])
    return blend(rim,base,np.minimum(u-.10,.96-u)*10)


def fin(u,t):
    # A low polished accent sweeps away from the root. Leave the large
    # blade face in shadow, as on the concept's nose view.
    s=t-.13*u-.112*u*u
    col=ramp(s,[(-.25,(20,12,54)),(-.07,(53,23,112)),(.025,(80,39,149)),
                (.129,(126,101,190)),(.156,(76,66,157)),(.171,(28,11,68)),
                (.35,(33,17,78)),(.64,(17,9,41)),(1,(32,22,80))])
    col+=tint(band(u+.65*t-.79,.18),[12,12,26])
    col+=tint(band(s-.153,.009),[57,45,76])
    col+=tint(band(t-.997,.027),[160,141,181])
    col+=tint(band(u-.022,.027),[85,69,118])
    return col


def spine(t,j):
    # Across two raised folds, down their flanks and back to the belly.
    # The polished band sits on the actual crest. At the jet it blends
    # into one rounded housing, independent of the length of that panel.
    metal=ramp(j,[(0,(10,5,23)),(.64,(25,14,49)),(1.3,(31,23,75)),
                  (1.91,(81,69,137)),(2.21,(175,154,212)),(2.36,(218,217,244)),
                  (2.6,(87,83,161)),(3.04,(51,33,111)),(3.9,(25,13,64)),
                  (5.4,(17,8,42)),(6.28,(65,35,125)),(6.69,(95,45,176)),
                  (7.32,(40,17,79)),(8.06,(16,9,33)),(9.1,(35,15,80)),
                  (10,(17,12,39)),(11.1,(42,26,95)),(12,(89,55,158)),
                  (12.36,(133,98,186)),(13,(41,26,85)),(15,(21,11,59)),(16,(90,51,151))])
    # A reflected strip of sky rolls along the real crease, brightest
    # in front of the well. Keep the neighbouring valleys in shadow.
    metal+=tint(band(j-2.14-.33*np.sin(15*t),.28)*band(t-.32,.31),[65,70,66])
    metal+=tint(band(j-3.04,.48)*band(t-.38,.365),[28,36,51])
    metal+=tint(band(j-6.88,.20)*band(t-.49,.33),[52,46,81])
    metal+=tint(band(j-13.2,.62)*band(t-.49,.35),[35,25,40])
    metal+=tint(band(t-.62,.058),[44,2,68])
    aft=ramp(j,[(0,(35,21,73)),(2,(59,38,107)),(3.4,(102,84,160)),
                (3.89,(180,162,225)),(4.28,(72,55,132)),(6.3,(35,19,76)),
                (8.8,(19,10,42)),(10.6,(104,71,158)),(11.5,(47,24,96)),
                (13,(21,9,50)),(16,(29,16,75))])
    aft+=tint(band(j-3.8,.37),[71,74,58])+tint(band(j-6.82,.75),[19,13,29])
    return blend(metal,aft,(t-.675)*5.7)

def halo(u,t):
    # The UV seam is at three o'clock. Phase is periodic in u.
    a=2*math.pi*u
    s=t+.022*np.sin(2*a-5*t)+.017*np.cos(3*a-4*t)
    color=blend(np.array([255.,25.,193.]),np.array([7.,182.,255.]),
                .5+.5*np.tanh(3*np.cos(a-.47*t)))
    strength=.895+.11*np.sin(2*a-9*t)+.068*np.sin(26*s)
    hot=band(s-.198,.084)+band(s-.67,.052)+.83*band(s-.878,.027)
    hot+=.46*band(np.sin(a-4.7*s),.26)
    return blend(color*strength[...,None],[255,254,255],hot)


def bake(folder):
    rgb=np.zeros((1024,1024,3),dtype=float)
    rough=np.full((1024,1024),91,np.uint8)
    metal=np.full_like(rough,150)
    def put(bounds,field,r=86,m=146):
        x,y,w,h=bounds
        v,u=np.mgrid[:h,:w]
        rgb[y:y+h,x:x+w]=field(np.clip((u-4)/(w-9),0,1),np.clip((v-4)/(h-9),0,1))
        rough[y:y+h,x:x+w]=r
        metal[y:y+h,x:x+w]=m
    for k in range(2):
        put((0,k*394,800,394),lambda u,v:wing(u*16.83,v*7.50,k==1),100,125)
    # These two rectangles are in the unused space outside the swept edges.
    put((8,196,301,188),crescent,72,99)
    put((8,590,301,188),fin)
    put((0,790,800,234),lambda u,v:spine(u,v*16),78,170)
    put((804,396,220,391),shoulder,73,100)
    put((804,792,220,232),halo,64,0)

    def core(u,v):
        a,b=2*u-1,2*v-1
        r=np.hypot(a,b)
        spec=band(a+.40,.14)*band(b-.59,.115)
        return (np.array([5,3,13])+tint(np.clip(r,0,1)**13,[77,17,124])+
                tint(spec,[140,101,155])+tint(spec**5,[73,74,75])+
                tint(band(b+.55,.11)*band(a-.18,.51),[23,8,49]))
    put((804,0,220,218),core,48,43)
    # Each thin return uses its own palette strip with room at mip edges.
    ramps=[
        [(0,(45,73,193)),(.5,(34,127,213)),(1,(159,31,221))],
        [(0,(103,129,203)),(.46,(169,219,255)),(1,(231,143,255))],
        [(0,(22,12,45)),(.5,(50,30,91)),(1,(40,18,94))],
        [(0,(31,17,59)),(.3,(171,159,231)),(.49,(61,44,124)),(.72,(120,112,180)),(1,(45,36,106))],
        [(0,(113,58,197)),(.3,(199,170,240)),(.68,(247,221,255)),(1,(141,111,207))],
        [(0,(9,3,26)),(.5,(41,13,102)),(1,(19,4,47))],
        [(0,(97,37,187)),(.48,(164,101,246)),(1,(241,195,255))],
        [(0,(193,49,241)),(.44,(126,30,215)),(1,(36,158,245))]]
    for i,profile in enumerate(ramps):
        put((804,219+22*i,220,22),lambda u,v:ramp(u,profile),75,146)
    # Polish the actual perimeter with a very thin glint, fading into the
    # same dark steel as the panels on either side of the bevel.
    def edge(u,t):
        reflection=blend(np.array([24,113,238]),[166,54,236],.5+.48*np.sin(14*u))
        base=np.array([24,12,61])+tint(band(t-.74,.22),[26,23,62])
        return blend(base,reflection,band(t-.64,.148))+tint(band(t-.66,.07),[161,143,138])
    put((804,219,220,44),edge,55,171)
    for file,pixels in [('Alloy',rgb[:,:,::-1]),('Satin',rough),('Metal',metal)]:
        assert cv2.imwrite(str(folder/(file+'.png')),np.clip(pixels,0,255).astype('uint8'))


def coords(name,group,pos,n,param,wrap):
    x,y,z=pos
    def patch(rect,u,v):
        a,b,w,h=rect
        return ((a+4.5+(w-9)*min(1,max(0,u)))/1024,
                (b+4.5+(h-9)*min(1,max(0,v)))/1024)
    def strip(i,t):
        return patch((804,219+22*i,220,22),t,.5)
    if name=='Core':
        return patch((804,0,220,218),.5+.5*n[0],.5+.5*n[1])
    if name in ('Disk','Iris','Arc'):
        if name=='Arc':
            a=math.atan2(max(0,y-.55),x)/(2*math.pi)
            r=math.hypot(x,y-.55)
            return patch((804,792,220,232),a,.39+1.32*(r-.659))
        a=math.atan2(z-10.43,x)%(2*math.pi)
        if wrap and a<.01:a=2*math.pi
        return patch((804,792,220,232),a/(2*math.pi),param)
    kind=group[0] if isinstance(group,tuple) else group
    if kind in ('deck','under'):
        return patch((0,394 if kind=='under' else 0,800,394),z/16.83,abs(x)/7.50)
    if kind=='keel':
        return patch((0,790,800,234),z/16.83,param/16)
    if kind in ('crown','crescent'):
        return patch((8,196,301,188),*param)
    if kind=='shoulder' and isinstance(group,tuple):
        return patch((804,396,220,391),*param)
    if kind=='sail':
        return patch((8,590,301,188),*param)
    if kind=='edge' and isinstance(group,tuple):return strip(4,.62)
    if kind=='rim':
        h=y+.51*(abs(x)-.8)/(7.484138-.8)
        return patch((804,219,220,44),z/16.83,h/.17)
    row={'shoulder':3,'land':4,'groove':2,'seat':4,'collar':3,
         'lip':4,'edge':4,'barrel':5,'inside':6}[kind]
    return strip(row,.5+.42*math.cos(math.atan2(y+.11,x)*2-.76))
