"""Pixel Invader measurements. Run from the repo root. No model geometry.
Absolute sheet columns, unsigned distance from top centre row 651, height above
the keel. Keep right angles exact. A spline would round every pixel corner.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np

HERE = Path(__file__).resolve().parent
SHEET = HERE.parents[1]/'model-sheets/mythical/pixel-invader/pixel-invader-sheet.png'
ART = HERE.parents[1]/'next-round/short-fins/pixel-invader/pixel-invader.png'
# Front and rear columns at each change of half-span, including the dark leading edge.
WING = [(34,83,295,387),(83,100,314,404),(100,112,337,404),
        (112,140,337,420),(140,142,363,420),(142,167,363,420)]
TIP = (167,192,387,423)
# Body width changes independently of the stairs. Last narrow section supports rails.
HULL = [(46,70,7),(70,96,11),(96,127,14),(127,162,21),
        (162,209,29),(209,478,36),(478,495,15)]
# Raw side top row at each vertical riser, baseline 295. Last step is the deck.
SIDE = [(46,282),(70,276),(94,267),(125,258),(161,249),(207,236),(278,224)]
RAIL = [(419,220),(451,204),(474,219),(538,219)]
# Square marks, stripe segments and rail profiles are dimensioned in make_map.
SPAN = 480/1.15
W = SPAN/384
def stairs(bands):
    return ([(x,y) for a,b,x,z in bands for y in (a,b)] +
            [(z,y) for a,b,x,z in reversed(bands) for y in (b,a)])

def check():
    im = Image.open(SHEET).convert('RGB')
    d = ImageDraw.Draw(im)
    def line(points, closed=True):
        d.line(points + points[:int(closed)], fill='yellow',width=1)
    for sign in [-1,1]:
        for bands in [WING,[TIP],[(15,30,441,527)]]:
            line([(x,651+sign*y) for x,y in stairs(bands)])
        line([(x,651+sign*w) for a,b,w in HULL for x in (a,b)],False)
        d.rectangle((336,651+sign*61-14,365,651+sign*61+14),outline='white')
    for steps,end in [(SIDE,419),(RAIL[:-1],538)]:
        line([(x,y) for (a,y),(b,_) in zip(steps,steps[1:]+[(end,0)]) for x in (a,b)],False)
    line([(46,295),(467,295)],False)
    im.crop((24,185,557,850)).save(HERE/'pieces-check.png')
    # Background connected to the outer border only. Report raw bounds before
    # the two pixel halo allowance used for later outline comparisons.
    from scipy.ndimage import binary_fill_holes
    src=Image.open(SHEET).convert('RGB')
    for box in [(25,180,560,332),(25,444,560,850),(1090,444,1610,850),
                (610,180,1060,332),(610,575,1060,710)]:
        a=np.asarray(src.crop(box),float)
        y,x=np.where(binary_fill_holes(np.linalg.norm(a-a[0,0],axis=2)>60))
        print(box, x.min()+box[0],y.min()+box[1],np.ptp(x)+1,np.ptp(y)+1)
    art=Image.open(ART).convert('RGB')
    for p in [(904,304),(1037,410),(1038,376),(842,401),(1545,460)]:
        x,y=p
        print(p,np.median(np.asarray(art)[y-4:y+5,x-4:x+5],axis=(0,1)))
if __name__=='__main__':
    check()

