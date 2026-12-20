"""Seamless 113-stud fibre board and two scales of white T-bar above it.
Run with fresh names, e.g. python paint.py fibre1 standard1 large1.
"""
from pathlib import Path
import sys
import cv2
import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
N = 1024
y, x = np.indices((N, N), dtype=np.float32) + .5
rng = np.random.default_rng(5781)

def sat(a):
    return np.clip(a, 0, 1)

def bell(d, radius):
    return np.exp(-.5*(d/radius)**2)

def noise(sx=1, sy=None):
    w, h = round(N/sx), round(N/(sy or sx))
    f = rng.standard_normal((h,w), dtype=np.float32)
    if (h,w) != (N,N):
        f = cv2.remap(f,x*(w/N),y*(h/N),cv2.INTER_CUBIC,borderMode=cv2.BORDER_WRAP)
    return (f-f.mean())/f.std()

def grain():
    # 9 px per stud. Broken pockets, with a much shallower soft lip on the
    # light-catching side. No large marks, stains or per-board colour shifts.
    dust, pulp, flake = noise(), noise(2.35), noise(3.85)
    grain = .78*noise(6.2,1.9) + .38*noise(3.7,1.7) + .23*pulp + .2*dust
    speck = .76*pulp+.41*flake+.32*dust
    pits = 53*sat((speck-1.5)/1.06) + 58*sat((grain-1.57)/1.12)
    pits += 28*sat((flake-1.82)/1.2)
    pits = np.minimum(67,pits)
    value = 216 + .52*noise(55)+.67*noise(12)+2.7*dust+1.8*pulp+1.4*flake
    value += -pits + .32*(np.roll(pits,1,0)-np.roll(pits,-1,0))
    value += .14*(np.roll(pits,1,1)-np.roll(pits,-1,1))
    return np.dstack((value+1, value, value-4))

def grid(short):
    # One bay across X, two across Z. Work in studs so the bars
    # have the same physical width and edge profile at both panel sizes.
    step = short*2/N
    u, v = x*step, y*step
    # Centre a bay over the middle column of lamps. The three lamp rows
    # lie at Z = -550, 200, 700. Texture V increases towards negative Z.
    # Put the centreline on a pixel boundary even at 1/16 resolution.
    row = 32.25 if short == 86 else 75
    dx = u-short
    dy = (v+row)%short-short*.5
    def strip(d):
        gap = np.abs(d)-1.7
        cover = sat(.5-gap/step)
        # A contact shadow and a broader penumbra. Leave enough shade to
        # survive averaging with the white face of the tee at a distance.
        falloff = np.maximum(gap,0)
        shadow = .10*bell(falloff,5.15) + np.where(d>0,
                          .39*bell(falloff,.76)+.47*bell(falloff,3.25),
                          .13*bell(falloff,.75)+.18*bell(falloff,2.65))
        return cover,shadow
    barx, shade_x = strip(dx)
    bary, shade_y = strip(dy)
    cover = np.maximum(barx,bary)
    shadow = np.maximum(shade_x,shade_y)
    # Main runner along X. The short tees butt squarely against it.
    d = np.where(bary>=barx,dy,dx)
    metal = 239 + .65*noise() + .46*noise(7) - d*.72
    metal += 10*bell(d+1.4,.14)-11*bell(d-1.53,.13)
    metal -= 21*bell(np.abs(dy)-1.8,.12)*barx
    # Let the pinholes show through the penumbra. Keep a warm grey
    # pigment along the outer feather when the texture is reduced.
    pigment = 111+5*shadow
    soft = shadow*90/pigment
    alpha = cover + soft*(1-cover)
    value = (metal*cover+(214-pigment)*soft*(1-cover))/np.maximum(.0001,alpha)
    value = np.where(alpha<.002,103,value)
    warm = 1-cover
    return np.dstack((value+.5+6*warm, value, value-1-9*warm, alpha*255))

def save(name, pixels):
    if name=='-':
        return
    path = HERE/'tex'/(name+'.png')
    if path.exists():
        raise FileExistsError(path)
    Image.fromarray(np.uint8(np.clip(pixels+.5,0,255))).save(path)

if __name__=='__main__':
    fibre, standard, large = sys.argv[1:]
    save(fibre,grain())
    save(standard,grid(86))
    save(large,grid(120))

