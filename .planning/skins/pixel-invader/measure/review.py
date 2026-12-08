"""Measurement callouts on the original, with the proposed hidden faces beside it."""
from traced import HERE,ART,Image,ImageDraw,np
from PIL import ImageFont
ink='#101d40'
page=Image.new('RGB',(2280,941),'#f4f8fc')
page.paste(Image.open(ART),(0,0))
d=ImageDraw.Draw(page)
def label(x,y,msg,size=36,box=False):
    font=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',size)
    l,t,r,b=d.textbbox((0,0),msg,font=font)
    if box:d.rounded_rectangle((x-(r-l)/2-19,y-(b-t)/2-14,x+(r-l)/2+19,y+(b-t)/2+14),16,'white')
    d.text((x-(r+l)/2,y-(b+t)/2),msg,font=font,fill=ink)
def arrow(a,b):
    v=np.subtract(b,a); v=v/np.linalg.norm(v)
    c=np.array(b)-30*v
    w=14*np.array([-v[1],v[0]])
    for col,k in [('white',12),(ink,6)]:
        d.line([a,tuple(c)],col,k)
        d.line([tuple(c+w),b,tuple(c-w),tuple(c+w)],col,k,joint='curve')
        d.polygon([tuple(c+w),b,tuple(c-w)],col)
arrow((845,63),(1010,146))
label(675,54,'Lower both fins',38,True)
arrow((1276,551),(1349,466))
label(1220,569,'Keep the full span',36,True)
arrow((141,651),(188,790))
label(182,622,'Keep the long nose',34,True)
label(1976,65,'Proposed details',46)
p=Image.open(HERE/'proposal.png').convert('RGB')
def panel(box,y):
    a=p.crop(tuple(round(v*s) for v,s in zip(box,[p.width/540,p.height/304]*2)))
    a.thumbnail((544,411),Image.Resampling.LANCZOS)
    page.paste(a,(1976-a.width//2,y))
label(1976,153,'Underneath',34)
panel((133,1,398,215),188)
label(1976,661,'From behind',34)
# Measured rear elevation. Draw distant sections first. No accessories.
d.rectangle((1704,702,2247,858),'#bceaff')
def rect(left,right,low,high,colour):
    d.rectangle((1976+round(left*1.18),822-round(high*1.18),
                 1976+round(right*1.18),822-round(low*1.18)),colour)
navy='#182251'
cyan='#04fcfe'
lime='#c4fc1d'
pink='#fd03e5'
rect(-209,209,23,48,pink)
rect(-182,182,16,48,navy)
rect(-182,182,45,48,'#f402c3')
rect(-39,39,0,70,'#253776')
rect(-17,17,65,70,cyan)
rect(-39,39,0,35,navy)
for x in (-25,25):
    rect(x-8,x+8,31,70,navy)
    rect(x-8,x+8,63,70,cyan)
    rect(x-8,x+8,47,54,cyan)
for x,c in zip((-24,0,24),(lime,cyan,pink)):
    rect(x-7,x+7,11,25,c)
page.save(HERE/'review.jpg',quality=96,subsampling=0)

