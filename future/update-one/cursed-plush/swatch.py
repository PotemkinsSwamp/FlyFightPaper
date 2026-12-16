"""Generate a material test, independent of any airplane mesh.
Run in this directory. Only numpy, Pillow and OpenCV are required.
"""
import numpy as np
from PIL import Image
import cv2
from pathlib import Path
import sys
out=Path(sys.argv[1]) if len(sys.argv)>1 else Path('.')
out.mkdir(parents=True,exist_ok=True)
N=1024
rng=np.random.default_rng(327)
y,x=np.indices((N,N),dtype='f')
def noise(n):
    return cv2.resize(rng.standard_normal((n,n)).astype('f'),(N,N),interpolation=cv2.INTER_CUBIC)
def blur(a,s):return cv2.GaussianBlur(a,(0,0),s)
def clamp(a):return np.clip(a,0,1)
def smooth(a):
    q=clamp(a)
    return q*q*(3-2*q)
def mul(a,b):return a*b[:,:,None]
def mix(a,b,c):return a+mul(b-a,c)
def save(n,a):
    Image.fromarray(np.clip(a+.5,0,255).astype('uint8')).save(out/(n+'.png'))
nap=cv2.resize(np.array(Image.open('nap.png').convert('L'),dtype='f'),(N,N),interpolation=cv2.INTER_AREA)
nap=(nap-nap.mean())/nap.std()
rnd=noise(1024)
fine=noise(475)
wool=.85*noise(68)+.56*noise(159)+.33*fine+.26*rnd
grain=nap*.085+.012*rnd+.016*wool
# An independent patch of padding. Pinch the fabric at the seam and each needle hole.
a=.158
u=(x-363)*np.cos(a)+(y-370)*np.sin(a)
v=-(x-363)*np.sin(a)+(y-370)*np.cos(a)
dx=np.abs(u)-151
dy=np.abs(v)-115
sd=np.hypot(np.maximum(0,dx),np.maximum(0,dy))+np.minimum(0,np.maximum(dx,dy))-42
sd+=1.1*noise(35)+.4*wool
edge=737+.045*(x-580)+24*np.sin(x/215)+1.26*wool
d=y-edge
crease=x-846+.205*(y-186)+12*np.sin(y/190)+.65*wool
h=18*np.cos((x-490)/325)+18*np.cos((y-275)/310)-25*np.exp(-np.abs(d)/36)-13*np.exp(-np.abs(crease)/23)
h+=.5*noise(13)+.105*wool+.24*nap
fold=1-.48*np.exp(-np.abs(d)/11)-.32*np.exp(-np.abs(crease)/6)
cloth=mul(np.array([113,48,135],dtype='f'),(1+grain)*fold)
rough=np.full_like(x,.86)
thread=np.zeros_like(x)
cord=np.zeros_like(x)
holes=np.zeros_like(x)
pucker=np.zeros_like(x)
fib=np.zeros_like(x)
def stitch(x0,y0,x1,y1,r):
    x0,y0,x1,y1=np.array([x0,y0,x1,y1])+rng.uniform(-3,3,4)
    i,j=max(0,int(min(x0,x1)-94)),min(N,int(max(x0,x1)+94))
    if x1<0 or x0>N+75:return
    A,B=x1-x0,y1-y0
    l=np.hypot(A,B)
    X,Y=x[:,i:j]-x0,y[:,i:j]-y0
    t=(X*A+Y*B)/l
    c=(Y*A-X*B)/l+.018*l*np.sin(t/l*np.pi)
    R=np.hypot(c,np.maximum(0,abs(t-l*.5)-l*.5))
    taper=clamp(1-np.maximum(-t,t-l)/(r*.9))
    z=clamp(1-(R/r)**2)**.5
    stitchh=(r*(1.38*z+.25)+5*clamp(np.sin(t/l*np.pi)))*smooth((r-R+1)/2)
    tex=.5+.5*np.sin(c*1.77-t*.65)
    q=np.s_[:,i:j]
    cord[q]+=stitchh
    thread[q]=np.maximum(thread[q],smooth((r-R+1.3)/2))
    fib[q]=np.maximum(fib[q],tex*z)
    for t0 in [0,l]:
        D=np.hypot(t-t0,c)
        holes[q]+=np.exp(-(D/(r*1.45))**2)
        pucker[q]+=np.exp(-D/23)*smooth((76-D)/39)*(1+.25*np.cos(np.arctan2(c,t-t0)*5+D*.12))
def loc(U,V):
    return (363+U*np.cos(a)-V*np.sin(a),370+V*np.cos(a)+U*np.sin(a))
for sign in [-1,1]:
    for U in [-137,-67,5,77,139]:
        stitch(*loc(U,sign*132),*loc(U+6,sign*179),7.8)
    for V in [-96,-30,39,105]:
        stitch(*loc(sign*168,V),*loc(sign*216,V+4),7.6)
seam=lambda X:737+.045*(X-580)+24*np.sin(X/215)
for X in np.arange(-23,1080,112):
    if 600<X<910:continue
    for m in [1,-1]:
        stitch(X-31,seam(X-31)+m*34,X+34,seam(X+34)-m*34,9.5)
for Y in np.arange(45,510,77):
    X=846-.205*(Y-186)+12*np.sin(Y/190)
    stitch(X-17,Y-5,X+17,Y+4,6)
# Soft rolled patch edge, irregular hand sewing, contact darkening in the underlay.
patch=smooth((1-sd)/3)
lip=np.exp(-abs(sd+9)/7)
h+=patch*(16+16*clamp(1-(u/211)**2-(v/179)**2)+3*lip)-10*np.exp(-abs(sd)/12)
h-=7*holes+12*pucker
cloth=mul(cloth,1-.35*np.exp(-abs(sd)/16))
aqua=mul(np.array([80,200,214],dtype='f'),(1+.057*np.rot90(nap)+.018*wool+.016*rnd)*(1-.15*np.exp(-abs(sd+13)/3)))
albedo=mix(cloth,aqua,patch)
ambient=(1-.6*clamp(holes))*(1-.22*clamp(pucker))*(1-.42*blur(thread,7))
albedo=mul(albedo,ambient)
albedo=mix(albedo,mul(np.array([29,17,38],dtype='f'),1+fib*.6+.08*rnd),thread)
h+=cord+fib*.65
rough-=thread*.38
# Open the sample seam around a lobed cotton plug. This is height relief only.
cot=np.full_like(x,-500)
fluff=.32*wool+.15*rnd+.27*noise(230)
for X,Y,R in [(640,706,58),(731,669,76),(816,698,49),(742,746,58),(809,730,39),(670,743,36),(704,643,36),(770,691,45),(683,708,53),(755,698,42),(734,710,42)]:
    dist=np.hypot(x-X,y-Y)-fluff*2.2
    cot=np.maximum(cot,np.where(dist<R,R*.65*clamp(1-(dist/R)**2)**.56+R*.08,-500))
m=clamp(blur(smooth((cot-1)/10),1.95)+fluff*.15*blur(smooth((cot-1)/9),8))
albedo=mul(albedo,1-.56*blur(m,13))
albedo=mix(albedo,mul(np.array([237,221,207],dtype='f'),.85+.03*fluff+.16*clamp(cot/44)),m)
# The plug bridges the opening, so the fabric groove must end under the cotton.
h=h+(5-h)*blur(m,6)+blur(np.maximum(0,cot),4.3)+m*fluff*.2
whiskers=np.zeros((N,N),np.uint8)
for i in range(1250):
    X,Y,R=[(640,706,58),(731,669,76),(816,698,49),(742,746,58),(809,730,39)][i%5]
    angle=rng.uniform(0,2*np.pi)
    t=np.linspace(-9,rng.uniform(6,33),10)
    off=np.sin(t*.12+rng.uniform(0,6))*rng.uniform(1,6)+t*rng.uniform(-.6,.6)
    vx=np.cos(angle)*(R+t)-np.sin(angle)*off
    vy=np.sin(angle)*(R+t)+np.cos(angle)*off
    cv2.polylines(whiskers,[np.int32(np.stack([vx+X,vy+Y],1))],False,int(rng.integers(20,125)),1,cv2.LINE_AA)
albedo=mix(albedo,np.array([255,241,231],dtype='f'),(whiskers/255)*(1-m))
rough+=m*.09
# Bake occlusion into colour. Export tangent normals in OpenGL convention.
valleys=0
for s in [3,9,24]:valleys+=np.maximum(0,blur(h,s)-h)/(s*3.6)
albedo=mul(albedo,np.exp(-.77*valleys))
def unit(a):return a/np.linalg.norm(a,axis=-1,keepdims=True)
gy,gx=np.gradient(blur(h,1.1))
normal=unit(np.dstack([-gx,gy,np.ones_like(x)]))
save('Color',albedo)
save('Normal',127.5*(normal+1))
save('Roughness',rough*255)
# Re-read the three exported maps only. No displacement or geometry is used in this preview.
def read(n):return np.asarray(Image.open(out/(n+'.png')),dtype='f')/255
from functools import lru_cache
@lru_cache(1)
def load_maps(size):
    def scaled(a):return cv2.resize(a,(size,size),interpolation=cv2.INTER_AREA)
    n=unit(scaled(read('Normal'))*2-1)
    al=scaled(read('Color'))**2.2
    rough=scaled(read('Roughness'))
    return n,al,rough
def light(size,dir):
    n,al,rough=load_maps(size)
    L=unit(np.array(dir,dtype='f'))
    lam=clamp(n@L)
    spec=clamp(n@unit(L+[0,0,1.]))**(6+75*(1-rough))
    lit=mul(al,.34+lam*1.06)
    sheen=spec*(1-rough)**2*.15+clamp(1-n[:,:,2])**2*lam*.042
    return 255*clamp(lit+sheen[:,:,None])**(1/2.2)
for s,suffix in [(1024,''),(256,'Small'),(96,'Far')]:
    save('Left'+suffix,light(s,[-.8,.72,.77]))
    save('Right'+suffix,light(s,[.89,.19,.72]))

# This is a moving light only. Each frame uses the same exported maps.
from zipfile import ZipFile
with ZipFile(out/'plush-maps.zip','w') as z:
    for name in ['Color.png','Normal.png','Roughness.png']:
        z.write(out/name,name)
frames=[]
for t in np.arange(72)*np.pi/36:
    frame=Image.fromarray(np.uint8(light(520,[-np.cos(t),np.sin(t),.51])))
    if not frames:
        palette=frame.quantize(256)
    frames.append(frame.quantize(palette=palette,dither=Image.Dither.NONE))
frames[0].save(out/'relight.gif',save_all=True,append_images=frames[1:],loop=0,duration=70,optimize=False)
