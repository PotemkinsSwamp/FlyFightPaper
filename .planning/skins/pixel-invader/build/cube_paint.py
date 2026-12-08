"""Continuous soft cube boundaries in the colour atlas, with no geometry cuts.
Reuse a repeating patch per material. Map each existing quad in plane coordinates
so even tiny subdivisions share the same shade across a flat surface.
"""
import numpy as np
from PIL import Image

def paint(rd,vertices,faces,materials,palette,part_ids):
    period=24.5
    scale=2
    pitch=period*scale
    atlas=np.zeros((1024,1024,3),np.uint8)
    glow=np.zeros((1024,1024),np.uint8)
    slots={c:divmod(i,3) for i,c in enumerate(sorted(set(materials)))}
    assert len(slots)<=9
    y,x=np.mgrid[:340,:340]+.5
    def seam(t):
        d=abs((t+pitch/2)%pitch-pitch/2)/scale
        return np.exp(-.5*(d/1.15)**2)
    grid=(1-(1-seam(x))*(1-seam(y)))
    for c,(row,col) in slots.items():
        sl=np.s_[340*row:340*(row+1),340*col:340*(col+1)]
        shade=1-dict(cyan=.22,lime=.19,tip=.20,navy=.115).get(c,.145)*grid
        atlas[sl]=np.rint(shade[:,:,None]*palette[c]).astype('uint8')
        glow[sl]=dict(cyan=105,lime=92,pink=60,tip=108,white=255).get(c,0)
    uv=[]
    v=np.asarray(vertices,float)
    for i,c in enumerate(materials):
        p=v[np.asarray(faces[2*i:2*i+2])]
        axes=np.where(np.ptp(p.reshape(-1,3),axis=0)>0)[0]
        assert len(axes)==2
        q=(p-[242,-period/2,16])[:,:,axes]*scale
        # A single square is one cube face. Put the shade at its perimeter.
        if part_ids[i] in (10,12,13,15,16,18,19,20,21):
            q=(q-q.min(axis=(0,1)))/np.ptp(q,axis=(0,1))*pitch
        q-=np.floor((q.min(axis=(0,1))-10)/pitch)*pitch
        assert q.min()>=9.99 and q.max()<333
        row,col=slots[c]
        q=(q+[340*col,340*row])/1024
        q[:,:,1]=1-q[:,:,1]
        uv.extend(q)
    Image.fromarray(atlas).save(rd/'skin-color.png')
    Image.fromarray(glow).convert('RGB').save(rd/'skin-glow.png')
    Image.new('RGB',(1024,1024),(128,128,255)).save(rd/'skin-normal.png')
    return uv
