"""Procedural additive falloff masks for the local palm flash. Run without Studio."""
from pathlib import Path
import numpy as np
from PIL import Image
folder=Path(__file__).resolve().parent
y,x=(np.mgrid[0:256,0:256]+.5)/128-1
r=np.hypot(x,y)
theta=np.arctan2(y,x)
def write(name,rgb,power):
    feather=np.clip((1-r)*9,0,1)
    rgba=np.empty((256,256,4),float)
    rgba[:,:,:3]=rgb
    rgba[:,:,3]=255*np.clip(feather*power,0,1)
    Image.fromarray(np.uint8(np.round(rgba))).save(folder/(name+'.png'))
# A concentrated white-lilac point with a soft corona. Peak at the center, not the boundary.
write('Core',[255,247,255],.72*np.exp(-11*r*r)+.37*np.exp(-4.9*r*r))
# Dissolve short curls into the falloff, with no complete rings or spokes.
haze=np.exp(-4.4*r*r)*(.94+.06*np.cos(3*theta+r*6))
filament=np.zeros_like(x)
for phase,rad,width,brightness in [(.25,.72,.56,.62),(2.88,.73,.46,.7),(4.75,.65,.37,.43),(1.77,.59,.33,.31)]:
    t=np.angle(np.exp(1j*(theta-phase)))/width
    arc=rad+.071*np.sin(3.8*t)+.072*t
    d=r-arc
    fade=np.exp(-2.4*t*t)
    filament+=brightness*fade*(.79*np.exp(-(d/.013)**2)+.38*np.exp(-(d/.044)**2))
    filament+=.3*fade*np.exp(-((d+.038*t+.026)/.009)**2)
for u,v in [(.65,.06),(-.64,.23),(-.45,-.45),(.57,-.39),(.16,.68),(-.52,.41)]:
    d=(x-u)**2+(y-v)**2
    filament+=np.exp(-d/.00021)+.35*np.exp(-d/.002)
rgb=np.array([146,54,255])+np.clip(filament[:,:,None]*2,0,1)*[83,112,0]
write('Aura',rgb,.81*haze+filament)
