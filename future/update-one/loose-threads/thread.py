"""Paint the yarn and lint at their actual proportions. Reuse the doll's eye button topology."""
from pathlib import Path
import struct,json
import numpy as np
from PIL import Image, ImageDraw
here=Path(__file__).resolve().parent
felt=here.parent/'cursed-plush'
rng=np.random.default_rng(39)
def bitmap(channels):
    return Image.fromarray(np.clip(np.stack(channels,axis=-1),0,255).astype('uint8'))

def fibers():
    # Circumferential UVs wrap continuously. Comb in loose fibers at three
    # lengths, some dense enough to read as clumps from the chase camera.
    atlas=Image.new('RGBA',(2048,1024))
    curse=Image.new('RGBA',atlas.size)
    y,x=np.mgrid[0:1:256j,0:1:2048j]
    tau=np.pi*2
    for band in range(2):
        ang=tau*y+.75*np.sin(32*x+.4*np.sin(tau*y))+.34*np.sin(63*x+tau*y)
        sweep=ang-29*x+.15*np.sin(ang*3+18*x)
        wool=np.zeros_like(y)
        for f,amp in [(3,.27),(7,.19),(13,.12),(29,.094),(55,.06)]:
            wool+=amp*np.cos(f*sweep+1.8*np.sin(x*48+ang+f)+.33*np.sin(189*x+f))
        fibers=Image.new('L',(2048,256))
        pen=ImageDraw.Draw(fibers)
        for _ in range(5100):
            start=rng.uniform(-210,2048)
            a=rng.uniform(0,256)
            n=rng.uniform(20,230)
            h=rng.uniform(4,16)
            b=rng.uniform(0,tau)
            tone=int(rng.uniform(55,255))
            span=rng.uniform(-.1,1.15)
            pts=[(start+n*t,a+span*n*t+h*np.sin(b+t*5)+3*np.cos(11*t+b)) for t in np.arange(0,1,.055)]
            for off in [-256,0,256]:
                pen.line([(u,v+off) for u,v in pts],tone,width=1)
        hair=np.array(fibers)/255.
        sat=np.clip(.48+.20*np.sin(ang)+.55*wool+.50*hair+.055*rng.standard_normal(x.shape),0,1)
        if not band:
            a=np.clip(.56+.54*wool+.64*hair,.065,.95)
            channels=[46+155*sat**1.9,16+83*sat**2.6,86+144*sat,255*a]
        else:
            a=np.clip(.07+.47*wool+.89*hair,0,.79)
            channels=[121+126*sat**1.8,39+107*sat**2,167+87*sat,255*a]
        atlas.paste(bitmap(channels),(0,band*256))
        # The same yarn pattern lit through the pile. The center can reach
        # lavender-white on a beat while individual fibers remain visible.
        if not band:
            lit=[160+142*sat,75+208*sat,249+6*sat,255*np.minimum(1,a*1.22)]
        else:
            lit=[155+118*sat,43+93*sat,246+9*sat,255*np.minimum(1,a*1.5)]
        curse.paste(bitmap(lit),(0,band*256))
    y,x=np.mgrid[0:1:128j,0:1:2048j]
    for k,(dark,bright) in enumerate([((144,7,73),(255,77,161)),((2,69,112),(41,233,252))]):
        twist=(49*x+3*y)*tau
        channel=(.5+.5*np.cos(twist))**.48
        strands=.065*np.sin(twist*7+.6*np.sin(x*47))+.03*rng.standard_normal(x.shape)
        lit=np.clip(.26+.68*channel+.21*np.sin(tau*y)+strands,0,1)
        sheen=np.maximum(0,np.cos(twist-1.1))**7*(.24+.21*np.sin(tau*y))+.10*lit**3
        rgb=[v+(p-v)*lit+(255-p*.65)*sheen for v,p in zip(dark,bright)]
        atlas.paste(bitmap(rgb+[np.full_like(x,255)]),(0,512+k*128))
    for k,tint in enumerate([(247,106,185),(102,220,246),(219,141,255),(255,212,245)]):
        y,x=np.mgrid[0:1:64j,0:1:2048j]
        a=np.clip(.62+.29*np.sin(54*x+k)+.13*np.sin(113*x),0,1)
        atlas.paste(bitmap([v*(.89+.11*np.sin(82*x+tau*y)) for v in tint]+[a*255]),(0,768+64*k))
    atlas.save(here/'Wool.png')
    curse.paste(atlas.crop((0,512,2048,768)),(0,512))
    for k,tint in enumerate([(255,118,240),(143,212,255),(227,154,255),(255,235,255)]):
        a=np.clip(.83+.22*np.sin(54*x+k)+.09*np.sin(113*x),0,1)
        curse.paste(bitmap([v*(.96+.04*np.sin(82*x+tau*y)) for v in tint]+[a*255]),(0,768+64*k))
    curse.save(here/'Curse.png')

def skein(cord,remote):
    # A fixed topology. Each tube starts straight with its own center X.
    # The client infers its strand, station and radial vector from the bind pose.
    rows,faces=[],[]
    for k in range(10 if remote else 16):
        if (k in (6,7))!=cord:continue
        sides,steps=(7,80) if k<6 else (9,80) if k<8 else (3,80)
        if remote:
            sides,steps=(5 if k<6 else 6 if k<8 else 3),40
        offset,span=(0,256) if k<3 else (256,256) if k<6 else (512+128*(k-6),128) if k<8 else (768+64*(k%4),64)
        start=len(rows)
        for i in range(steps+1):
            for j in range(sides+1):
                ang=np.pi*2*j/sides
                c,s=np.cos(ang),np.sin(ang)
                u=i/steps
                uv=(u,(offset+2+(span-4)*j/sides)/1024)
                rows.append((k-(6.5 if cord else 4.5 if remote else 7.5)+c*.25,.25*s,36*u-18,c,s,0,*uv,0,0,127,127))
                if i<steps and j<sides:
                    ix=start+i*(sides+1)+j
                    faces.extend([(ix,ix+1,ix+sides+2),(ix,ix+sides+2,ix+sides+1)])
    name=('Far' if remote else '')+('Cord.mesh' if cord else 'Roving.mesh')
    with (here/name).open('wb') as out:
        out.write(b'version 2.00\n'+struct.pack('<HBBII',12,36,12,len(rows),len(faces)))
        for row in rows:out.write(struct.pack('<8f4b',*row))
        for face in faces:out.write(struct.pack('<3I',*face))

def buttons():
    raw=bytearray((felt/'button.mesh').read_bytes())
    n=struct.unpack_from('<I',raw,17)[0]
    v=np.ndarray((n,8),'<f',raw,25,(36,4))
    centre=np.array([24.5,39.6,154.9])
    axis=np.array([.39,.72,-1])
    axis/=np.linalg.norm(axis)
    e=np.array([1.,0,.39])
    e/=np.linalg.norm(e)
    fit=json.loads((felt/'fit.json').read_text())['button']
    pts=(v[:,:3]+(np.array(fit['min'])+fit['max'])/2)*465/16.83-centre
    uv=pts@np.stack([e,np.cross(e,axis)]).T
    v[:,6:8]=uv/40+.5
    seam=np.linalg.norm(uv.reshape(-1,3,2),axis=2).max(1)<13.2
    seam&=(pts@axis).reshape(-1,3).max(1)>3.15
    v[np.repeat(seam,3),6:8]=.005
    (here/'Button.mesh').write_bytes(raw)
    y,x=np.mgrid[-20:20:256j,-20:20:256j]
    r=np.hypot(x,y)
    light=185+58*np.exp(-((r-15.7)/1.65)**2)-86*np.exp(-((r-12.7)/1.3)**2)
    for a in [-1,1]:
        for b in [-1,1]:
            d=np.hypot(x-6*a,y-6*b)
            light+=44*np.exp(-((d-3.6)/.7)**2)-164*np.clip((3.5-d)*2,0,1)
    light[r>17.8]=145
    light[:6,:6]=255
    for shade,color in enumerate([(255,43,127),(19,210,234),(176,76,229)],1):
        rgb=np.array(color)
        button=rgb*(light[...,None]/191)+np.maximum(0,light[...,None]-200)*1.08
        button[:6,:6]=[255,219,233]
        Image.fromarray(np.clip(button,0,255).astype('uint8')).save(here/f'Polish{shade}.png')

if __name__=='__main__':
    fibers()
    for remote in (False,True):
        skein(False,remote)
        skein(True,remote)
    buttons()
