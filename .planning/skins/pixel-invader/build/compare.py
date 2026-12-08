"""Same crop in the approved picture and the isolated module render."""
from make_spec import *
from traced import ART
r=B/sys.argv[1]
for g,box in dict(hull=(120,170,1240,865),stripe=(132,201,1055,858),wings=(823,287,1625,619),tail=(900,89,1310,330)).items():
 a=Image.open(ART).crop(box);b=Image.open(r/g/'hero.png').crop(box)
 out=Image.new('RGB',(a.width,2*a.height+8),'white');out.paste(a);out.paste(b,(0,a.height+8))
 out.save(r/('close-'+g+'.jpg'),quality=96)
a=Image.open(M/'underside.png').crop((50,180,950,1215));out=Image.new('RGB',(1800,1035),'white');out.paste(a)
for f,y,h in [('under',0,790),('back-straight',790,245)]:
 b=Image.open(r/'lights'/(f+'.png'));b.thumbnail((900,h));out.paste(b,(900,y))
out.save(r/'close-lights.jpg',quality=95)

