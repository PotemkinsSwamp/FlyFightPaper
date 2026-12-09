"""A shared painted glass pane and dark iron folds. Only the glass emits."""
from pathlib import Path
import numpy as np
from PIL import Image
D=Path(__file__).resolve().parent
j,i=np.mgrid[:256,:256];x=(i-84)/76;y=(160-j)/152
clip=lambda t:np.clip(t,0,1)
ga=lambda t:np.exp(-t*t)
def mix(a,b,f):return np.asarray(a)+(np.asarray(b)-a)*clip(f)[:,:,None]
def tongue(rows):
 h,c,w=np.array(rows).T
 width=np.interp(y,h,w);mid=np.interp(y,h,c)
 return clip((width-abs(x-mid))/.018+.5)*((y>=h[0])&(y<=h[-1]))
main=tongue([(.08,0,0),(.12,.01,.15),(.21,.015,.23),(.30,.04,.22),(.39,.073,.14),(.47,.063,.095),(.57,-.025,.061),(.65,-.072,.034),(.73,-.052,.017),(.82,.018,0)])
left=tongue([(.11,-.05,0),(.19,-.145,.12),(.28,-.24,.09),(.38,-.26,.057),(.45,-.23,.025),(.54,-.15,0)])
right=tongue([(.12,.055,0),(.21,.19,.103),(.31,.274,.079),(.4,.30,.044),(.50,.258,.016),(.59,.19,0)])
core=tongue([(.09,0,0),(.18,-.015,.111),(.25,-.035,.09),(.31,.01,.052),(.42,.04,0)])
fire=np.maximum.reduce([main,left,right]);halo=ga(x/.68)*ga((y-.29)/.47)
edge=clip((1-abs(x))/.21)*clip(y/.1)*clip((1-y)/.23)
glass=mix([3,27,23],[21,181,46],(.26+.74*halo)*(.3+.7*edge))
glass=mix(glass,[63,244,61],halo**1.6*.83)
glass=mix(glass,[144,255,111],fire*(.85+.15*y))
glass=mix(glass,[238,255,204],core)
glass+=((ga((x+.70-.18*y)/.027)*.22+ga((x-.58-.18*y)/.065)*.09)*edge)[:,:,None]*[94,168,125]
glow=clip((.04+.35*halo)*edge+.52*fire+.35*core)
# Iron shares a strip across the bevels. A green reflection falls off towards each corner.
u=(i-182)/64;v=(j-10)/143
grain=np.random.default_rng(12).normal(0,1.65,i.shape)
rim=ga(u/.017)+ga((u-1)/.017)+ga(v/.012)+ga((v-1)/.012)
metal=mix([15,24,29],[50,72,45],.27+.34*ga((u-.36)/.35)+.27*v)
metal+=rim[:,:,None]*[100,94,38]+grain[:,:,None]
metal+=ga((u-.5)/.37)[:,:,None]*clip(v)[:,:,None]*[0,19,3]
# Cap triangles taper to the apex. Fine olive highlights follow the actual sloping edges.
a=(i-80)/66;b=(j-179)/65
roof=mix([14,24,24],[65,89,48],.13+.35*b+.22*a)
roof+=(ga((abs(a)-b)/.024)+ga((b-1)/.018))[:,:,None]*[120,109,43]+grain[:,:,None]
rgb=np.where((i>170)[:,:,None],metal,np.where((j>169)[:,:,None],roof,glass))
glow[(i>170)|(j>169)]=0
Image.fromarray(np.uint8(np.clip(rgb,0,255))).save(D/'color.png')
Image.fromarray(np.uint8(glow*255)).save(D/'glow.png')
