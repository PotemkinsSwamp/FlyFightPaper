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
    y,x=np.mgrid[-1:1:512j,0:1:2048j]
    y+=.022*np.sin(x*86)+.039*np.sin(50*x+5*y)
    cloud=np.zeros_like(y)
    for f,amp in [(24,.25),(58,.17),(120,.13),(442,.065)]:
        cloud+=amp*np.cos(y*f+4*np.sin(x*29+y*3)+2*np.sin(x*65+f)+1.5*np.sin(82*x+4*y))
    hairs=Image.new('L',(2048,512))
    pen=ImageDraw.Draw(hairs)
    for _ in range(7900):
        start=rng.uniform(-160,2048)
        a=rng.normal(0,97)
        n=rng.uniform(50,300)
        h=rng.uniform(4,19)
        b=rng.uniform(0,6.28)
        pen.line([(start+n*t,256+a+h*np.sin(b+6*t)+6*np.cos(b+9*t)+2*np.sin(17*t)) for t in np.arange(0,1,.05)],
                 int(rng.uniform(40,230)),width=1)
    hair=np.array(hairs)/255.
    sat=np.clip(.55-.42*y+.55*cloud+.27*hair+.04*rng.standard_normal(y.shape),0,1)
    a=np.clip((1.09-abs(y)*1.58+.15*cloud)+.54*hair,0,1)*np.clip((1-abs(y))*8,0,1)
    roving=bitmap([64+146*sat**1.7,16+80*sat**2.7,95+144*sat,255*a])
    y,x=np.mgrid[-1:1:96j,0:1:2048j]
    phase=x*2*np.pi*71+y*3.3
    rope=(.52+.48*np.cos(phase))**2
    bright=np.clip(.74-.36*y*y-.16*y+.36*rope+.12*np.maximum(0,np.cos(phase-1.2))**9+.042*rng.standard_normal(x.shape),0,1)
    a=np.clip((.86+.052*rope-abs(y))*20+rng.normal(0,.29,x.shape),0,1)
    twist=bitmap([bright*255]*3+[255*a])
    atlas=Image.new('RGBA',(2048,640))
    atlas.paste(roving)
    atlas.paste(twist,(0,528))
    atlas.save(here/'Skein.png')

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
    buttons()
