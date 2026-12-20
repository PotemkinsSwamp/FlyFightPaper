"""Generate a shared matte charcoal / yellow alloy / steel surface in the existing Shredder UVs."""
import numpy as np
import cv2
from build import out, charcoal, rim, slot, bolts, SOLID

S = 2
N = 1024*S
def render():
    rng=np.random.default_rng(497)
    color=np.zeros((N,N,3),np.uint8)
    metal=np.zeros((N,N),np.uint8)
    rough=np.full((N,N),140,np.uint8)
    def band(lo,hi,rgb,m,r):
        sl=slice(lo*S,hi*S)
        color[sl]=np.clip(rgb,0,255)
        metal[sl]=np.clip(m,0,255)
        rough[sl]=np.clip(r,0,255)

    # Redraw the original charcoal wing at twice the texel density.
    # No patterned relief on the wing, spine or tail cover.
    charcoal(color,np.random.default_rng(5848),S)
    top=color[:480*S]
    yellow=(top[:,:,0]>195)&(top[:,:,2]<141)
    rough[:480*S]=np.where(yellow,86,180)
    metal[:480*S]=np.where(yellow,155,0)
    def line(path,rgb,w,closed=False,m=None,r=None):
        line=np.rint(np.array(path)*S).astype('int32')
        for img,tint in ((color,rgb),(metal,m),(rough,r)):
            if tint is not None:
                cv2.polylines(img,[line],closed,tint,round(S*w),cv2.LINE_AA)
    # Caution stripes follow the same unit spacing on the wing and tail fins.
    y,x=np.mgrid[484*S:675*S,:N].astype(np.float32)/S
    t=((x-560)/104+(y-574)*.37/33)%1.04
    light=t<.52
    reflection=18*np.exp(-((x+.46*y-836)/169)**2)+7*np.sin(x*.016+y*.005)
    brush=rng.normal(0,2,(y.shape[0],1))+rng.normal(0,1.6,y.shape)
    value=np.where(light[:,:,None],[250,182,12],[33,35,42])+(brush+reflection)[:,:,None]*[.36,.73,.47]
    band(484,675,value,np.where(light,159,50),np.where(light,90,133)+brush)
    def tape(points):return [(560+104*x,574+33*z) for x,z in points]
    for border in (rim,slot):
        line(tape(border),(75,48,17),3.5,True,172,82)
        line(tape(border),(255,219,99),1.6,True,144,75)
    for xx,zz in bolts:
        cv2.ellipse(color,tuple(round(v*S) for v in tape([(xx,zz)])[0]),(30*S,10*S),0,0,360,(25,24,22),-1,cv2.LINE_AA)

    # Radial steel on the cutter ends. Lathed grooves line up with the teeth.
    y,x=np.mgrid[675*S:810*S,:N].astype(np.float32)/S
    radius=np.hypot(x-110,y-744)
    steel=144+11*np.sin(radius*3)+34*np.cos(np.arctan2(y-744,x-110)*2)
    steel+=59*np.exp(-((radius-52)/1.6)**2)-66*(radius<39)
    for row,sign in ((679,1),(744,-1)):
        u=(x-237)*5.46/758-2.73
        h=(y-row)/62
        dist=np.abs((u+.25*sign+.5)%1-.5)
        belt=139+43*np.cos(4*np.pi*(h+.09))+13*np.sin(10*np.pi*h)
        belt+=52*np.exp(-((h-.245)/.034)**2)+30*np.exp(-((h-.73)/.046)**2)
        belt*=.43+.57*np.clip((dist-.1)/.125,0,1)
        for edge in (.24,.399,.488):
            belt-=76*np.exp(-((dist-edge)/.009)**2)
            belt+=42*np.exp(-((dist-edge+.014)/.007)**2)
        steel=np.where((x>201)&((y<743) if sign==1 else (y>=743)),belt,steel)
    band(675,810,steel[:,:,None]*[.985,1.005,1.045],202,91+6*np.sin(x*3))

    # Machined silver heads with a beveled cross cut and an inset shadow.
    y,x=np.mgrid[810*S:N,:N].astype(np.float32)/S
    dx,dy=x-102,y-903
    rad=np.hypot(dx,dy)
    turn=np.arctan2(dy,dx)
    value=183+30*np.cos(turn*2+.64)+6*np.cos(rad*2.2)+12*np.sin(dx*.045)
    value+=52*np.exp(-((rad-61)/3.3)**2)-92*np.exp(-((rad-70)/4.)**2)
    a,b=np.abs((dx+dy)*.7071),np.abs((dx-dy)*.7071)
    cut=np.maximum(np.minimum(a,b)-9.8,np.maximum(a,b)-47)
    value=np.where(cut<0,19+np.maximum(cut+5,0)*5,np.where(cut<3,142+104*np.sin(turn),value))
    band(810,1024,value[:,:,None]*[.98,1,1.035],np.where(cut<0,45,218),np.where(cut<0,186,76))
    # Several existing UV islands are single texels. Give them padded, flat
    # values so distance filtering cannot pull a different material onto a lip.
    swatches={
        'gold':((250,166,9),174,72),'edge':((255,226,107),144,71),
        'honey':((190,106,7),159,107),'inside':((27,29,35),0,142),
        'crease':((13,15,19),0,172),'wall':((74,73,72),138,114),
        'steel':((217,219,226),205,72),'dark':((59,60,65),160,109),
        'shine':((243,245,250),192,62),'rim':((133,140,149),210,100),
        'page':((247,244,235),0,208),'core':((110,115,125),182,109)}
    for i,key in enumerate(SOLID):
        for img,tint in zip((color,metal,rough),swatches[key]):
            img[810*S:, (503+i*42)*S:(545+i*42)*S]=tint
    return {'Shell':cv2.cvtColor(color,cv2.COLOR_RGB2BGR),
            'Metal':cv2.resize(metal,(512,512),interpolation=cv2.INTER_AREA),
            'Satin':cv2.resize(rough,(1024,1024),interpolation=cv2.INTER_AREA)}

def generate():
    folder=out/'Finish'
    folder.mkdir(exist_ok=True)
    for name,img in render().items():
        assert cv2.imwrite(str(folder/(name+'.png')),img)
    return folder

if __name__=='__main__':
    print(generate())
